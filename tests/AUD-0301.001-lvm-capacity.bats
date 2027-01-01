#!/usr/bin/env bats

SCRIPT="${BATS_TEST_DIRNAME}/../bin/AUD-0301.001-lvm-capacity.sh"

setup() {
    TEST_TMP="$(mktemp -d)"
    SHIM_BIN="${TEST_TMP}/bin"
    mkdir -p "${SHIM_BIN}"
    export CALLS_LOG="${TEST_TMP}/calls.log"
    : > "${CALLS_LOG}"

    cat <<'SHIM' > "${SHIM_BIN}/logger"
#!/usr/bin/env bash
printf 'logger %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/logger"

    export LOG_FILE="${TEST_TMP}/logs/automation.log"
    export STATE_DIR="${TEST_TMP}/state"
}

teardown() {
    rm -rf "${TEST_TMP}"
}

@test "script exists, is executable, and passes bash syntax check" {
    [ -f "${SCRIPT}" ]
    [ -x "${SCRIPT}" ]
    run bash -n "${SCRIPT}"
    [ "${status}" -eq 0 ]
}

@test "--help prints usage and exits 0" {
    run "${SCRIPT}" --help
    [ "${status}" -eq 0 ]
    [[ "${output}" == *"Usage:"* ]]
}

@test "unknown option exits non-zero with error message" {
    run "${SCRIPT}" --unknown-flag
    [ "${status}" -ne 0 ]
    [[ "${output}" == *"Unknown option"* ]]
}

@test "non-root execution is rejected with exit code 1" {
    if [[ "${EUID}" -eq 0 ]]; then
        skip "test runner is already root"
    fi
    run "${SCRIPT}" --dry-run
    [ "${status}" -eq 1 ]
    [[ "${output}" == *"must run as root"* ]]
}

@test "--dry-run returns 0 (OK) when vgs is available and makes no filesystem changes" {
    cat <<'SHIM' > "${SHIM_BIN}/vgs"
#!/usr/bin/env bash
printf 'vgs %s
' "$*" >> "${CALLS_LOG}"
printf 'vg0\t10.00g\n'
exit 0
SHIM
    chmod +x "${SHIM_BIN}/vgs"

    run env PATH="${SHIM_BIN}:${PATH}" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 0 ]
    [ ! -d "${STATE_DIR}" ]
    [ ! -f "${LOG_FILE}" ]
    [[ "${output}" == *"Detected VG vg0 free=10.00g"* ]]
}

@test "returns 3 (Unknown) when vgs is not installed" {
    local no_vgs_bin="${TEST_TMP}/no-vgs-bin"
    mkdir -p "${no_vgs_bin}"
    for cmd in bash basename chmod date dirname env install mkdir rm touch; do
        local p
        p="$(command -v "${cmd}")"
        ln -sf "${p}" "${no_vgs_bin}/${cmd}"
    done
    ln -sf "${SHIM_BIN}/logger" "${no_vgs_bin}/logger"

    run fakeroot env PATH="${no_vgs_bin}" "${SCRIPT}" --dry-run
    [ "${status}" -eq 3 ]
    [[ "${output}" == *"lvm2 not installed"* ]]
}
