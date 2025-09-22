Summary

- Add two standalone Clarity smart contracts: material-testing and project-compliance.
- No traits and no cross-contract calls, per requirements.
- Documentation added in README on main; contracts live on development.

What changed

- contracts/material-testing.clar
  - Register materials by 32-byte id with metadata and owner
  - Append test entries (code/value/units/note), maintain per-material count
  - Owner-only certification and revocation
  - Queries: get-material, is-certified, test-total, get-test, total-registered
- contracts/project-compliance.clar
  - Register projects by 32-byte id with metadata and owner
  - Declare per-project material usage with local certification flag
  - Owner-only status updates and finalize compliance
  - Queries: get-project, is-compliant, material-count, get-material-at
- Clarinet.toml updated to include both contracts

Validation

- Ran clarinet check; both contracts compile successfully.
- Public inputs validated for length and optionality; warnings are expected for public params.

Testing guidance

- Suggested flows:
  - material-testing.register-material -> submit-test -> certify-material
  - project-compliance.register-project -> declare-material-use -> set-material-status -> finalize-compliance
- Add tests in tests/*.test.ts using clarinet-js.

Operational

- Base: main (init + docs)
- Head: development (contracts and PR details)
- After merge, delete development branch.