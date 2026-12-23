# Contributing to twee-tools

Thanks for helping. A question or an idea you'd like to talk through goes in
[IFLoom's Discussions](https://github.com/IFLoom/ifloom/discussions), which twee-tools shares; a bug, a wrong finding
or a request goes in an [issue](https://github.com/IFLoom/twee-tools/issues/new/choose). Report a security problem
privately, as [SECURITY.md](.github/SECURITY.md) says.

## Set up

You need a stable Rust toolchain.

```sh
git clone https://github.com/IFLoom/twee-tools.git
cd twee-tools
cargo test
```

Some tests read Extwee's and twee-ts's test stories, and skip themselves without them. To run those too, clone them
into `fixtures/external/` at the commits CI uses (the "Clone the external fixtures" step of
[`.github/workflows/ci.yml`](.github/workflows/ci.yml)).

The README's [Development](README.md#development) section says what each crate does, where the fixtures are, and how to
update a built-in story format. `CONTEXT.md` defines the terms the code uses.

## Make a change

- **Checks.** `cargo fmt`, `cargo clippy --all-targets -- -D warnings` and `cargo test`. CI runs them on Linux, macOS
  and Windows.
- **Tests.** A fix comes with a test that fails without it; a new check comes with a fixture that shows what it finds,
  and one that shows what it lets pass.
- **The changelog.** A change someone using twee-tools would notice goes under **Unreleased** in
  [CHANGELOG.md](CHANGELOG.md).
- **The README** is the manual: a new command, option, `twee.toml` key or check is described there.

## Pull requests

For anything bigger than a fix, open an issue first, so the shape can be agreed before you write it. Every pull
request needs CI to pass and a review from the maintainer, who merges it; a pull request from a fork waits for a
maintainer to approve its first CI run.

## How a release happens

The maintainer runs `scripts/release.sh <version>`, which closes the changelog's Unreleased section and opens a pull
request for the release; once that's merged, `scripts/release.sh tag` tags it, and the tag's workflow builds every system's binary and publishes the GitHub release and the npm packages. The
README's [Development](README.md#development) section has the details.
