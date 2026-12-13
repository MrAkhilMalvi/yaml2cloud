# Contributing
1. Fork and create a branch.
2. Add or change one service at a time (see docs/ARCHITECTURE.md).
3. Run `terraform fmt -recursive` and `./scripts/validate.sh`.
4. Test apply and destroy in your own test account when possible.
5. Open a pull request that says what you tested.

Use least-privilege permissions. Never commit secrets or state.
