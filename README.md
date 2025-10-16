
Internify is a simple, on-chain internship matching system built with Clarity. It enables:

- Student registration and optional verification by an admin
- Employer registration and optional verification by an admin
- Employers to post internship openings
- Students to apply to openings
- A basic matching and acceptance flow (no cross-contract calls)

This project adheres to the constraints:
- Two independent contracts (no cross-contract calls, no trait usage)
- Clean, minimal Clarity with proper types
- Contracts compile with `clarinet check`

## Contracts

1) student-registry.clar
- Manages student profiles, verification flags, skills, and applications
- Students can register and maintain their profile
- Admin can verify students
- Read-only getters to inspect student data

2) employer-manager.clar
- Manages employer profiles and internship postings
- Employers can register and post internships (with requirements)
- Admin can verify employers
- Students are referenced by principal only (no calls to other contracts)

Note: There are no cross-contract calls between these contracts. They are designed to be used by off-chain flows together.

## Data Model Overview

- Principals identify students and employers
- Use maps to store profiles and postings
- Use lists and fixed-size buffers for basic indexing
- Errors are simple uint codes; success returns `(ok ...)` responses

## Getting Started

Requirements:
- Clarinet installed (https://github.com/hirosystems/clarinet)

Project layout (created with `clarinet new`):
- contracts/
- settings/
- tests/
- Clarinet.toml
- package.json

## Commands

- Create new contracts:
  clarinet contract new student-registry
  clarinet contract new employer-manager

- Check contracts syntax:
  clarinet check

## Development Notes

- No STX transfers are performed here; this is a basic registry/matching logic demo
- All lists are bounded with conservative maximum sizes to ensure predictable gas/compute usage
- Admin is set to the deploying principal; can be made configurable if desired

## Security Notes

- This example does not include advanced auth, upgradeability, or pausability
- All state transitions are intentionally straightforward and validated by simple predicates

## License

MIT
