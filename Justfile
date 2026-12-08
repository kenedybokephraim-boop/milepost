# Milepost Task Runner
# Listing tasks: `just` or `just --list`

set shell := ["bash", "-uc"]

# Default task: list all available tasks with descriptions
default:
    @just --list

# Build all smart contract WASM artifacts
build:
    cd protocol && cargo build --target wasm32v1-none --release

# Run smart contract tests (depends on build as registry tests import programme WASM)
test: build
    cd protocol && cargo test --all-features

# Mutation-test the programme contract; extra args go to cargo-mutants (see protocol/docs/testing-guide.md)
mutants *args:
    ./protocol/scripts/mutants.sh {{args}}

# Run formatting check and clippy linter (depends on build)
lint: build
    cd protocol && cargo fmt --all --check
    cd protocol && cargo clippy --all-targets --all-features -- -D warnings

# `npm ci` in the app puts the published versions back afterwards.
# Build and test the app in frontend/ against this checkout's bindings, after changing a contract
frontend-local-bindings frontend_dir="frontend":
    ./protocol/scripts/frontend-with-local-bindings.sh "{{frontend_dir}}"
    npm run build --prefix "{{frontend_dir}}"
    npm test --prefix "{{frontend_dir}}"

# Deploy contracts using deploy script
deploy:
    ./protocol/scripts/deploy.sh

# Seed protocol test data using seed script
seed:
    ./protocol/scripts/seed.sh
