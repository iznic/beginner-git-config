# beginner-git-config

Beginner-friendly git configuration for a new shell profile. The repo keeps a small `.gitconfig`, a TOML settings file, and an installer that backs up an existing config before linking the new one.

## What it sets
- Pulls use rebase by default.
- Color output is enabled for interactive terminals.
- `main` is the default branch for new repositories.
- Fetch prunes deleted remote branches.
- A few short aliases cover status, branch, checkout, and log.

## Usage
```sh
git clone https://github.com/iznic/beginner-git-config.git
cd beginner-git-config
./install.sh --dry-run
./install.sh
```
The installer reads `config/git.toml`, copies `.gitconfig` into place, and stores any previous file with the configured backup suffix.

## First commit
Run `git config --global user.name` and `git config --global user.email` once before committing. The shared file intentionally leaves identity fields empty.

## Edge cases
- Existing `.gitconfig` files are never overwritten silently.
- `--dry-run` prints the target path without touching the home directory.
- Missing config keys fall back to defaults inside the script.
- The script refuses to run when the target directory is missing.
- Symlink mode is the default; copy mode is available in the TOML file.

## Checks
```sh
./tests/check.sh
```
The test script validates shell syntax, parses the TOML file, and confirms the sample git config has the expected core keys.

## Caveats
- No user name or email is written, so set those yourself after install.
- The aliases assume a recent Git version.
- Only POSIX-style home directories are tested.
