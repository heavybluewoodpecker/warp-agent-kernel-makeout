# Contributing
Thanks for contributing to this project.

## Before you start
- Read `README.md` fully, especially safety and rollback sections.
- Do not test risky flashing steps on a device without a verified stock restore path.
- Keep changes focused and easy to review.

## Development workflow
1. Fork or branch from `main`.
2. Make your changes in a feature branch.
3. Keep commits small and descriptive.
4. Open a pull request with a clear summary, risks, and test results.

## Suggested branch naming
- `docs/<topic>`
- `build/<topic>`
- `kernel/<topic>`
- `fix/<topic>`

## Pull request checklist
- [ ] README/docs updated if behavior or steps changed
- [ ] Commands in docs are copy-pasteable
- [ ] Device target context is explicit (`XT2131-1 / denver`)
- [ ] Risk and rollback notes included for flash-related changes
- [ ] Verification steps/results included (`fastboot`, `adb`, kernel identity)

## Commit message guidance
- Use imperative subject lines, for example:
  - `docs: clarify stock restore workflow`
  - `build: document clang-r383902b1 toolchain setup`

## Reporting issues
When opening an issue, include:
- Device model and slot state if relevant
- Build/source/toolchain details
- Exact commands run
- Full error output
- Current boot state (`fastboot`/`adb` visibility, `/proc/version` if booted)
