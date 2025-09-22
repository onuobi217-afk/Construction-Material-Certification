# Construction-Material-Certification

Building material quality certification and safety compliance. This project defines two standalone Clarity contracts (no traits, no cross-contract calls):

- material-testing: Register materials and append test results, set certification flags.
- project-compliance: Record project-level usage of materials and track compliance status.

Branching model:
- main: initialization + documentation only.
- development: contracts and tests.

## Contracts Overview

material-testing
- register-material: add a new material with metadata and owner
- submit-test: append a test result with code/value/units
- certify-material: flag material as certified (owner only)
- revoke-certification: remove certification (owner only)
- queries: get-material, test-count, get-test, is-certified

project-compliance
- register-project: add a project with metadata and owner
- declare-material-use: record that a material-id is used in a project (with local status)
- set-material-status: update a material’s compliance status for the project (owner only)
- finalize-compliance: mark a project as compliant (owner only)
- queries: get-project, material-count, get-material-at, is-compliant

## Development

- Create contract scaffolds (on development): clarinet contract new <name>
- Check syntax and types: clarinet check

## Data Types

- IDs are fixed-size buffers for deterministic keys: material-id/project-id as (buff 32)
- Strings use ASCII with length caps, e.g., (string-ascii 32/64/128)

## Security & Notes

- No cross-contract calls; each contract validates only its own state.
- Input checks: non-empty strings, fixed buffer lengths.
- Year/timestamps are represented as uints; block height is not used.

## License

MIT (or your preferred license).