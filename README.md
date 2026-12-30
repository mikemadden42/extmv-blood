# extmv-blood

Tidy a directory by moving each regular file into a subdirectory named after
its extension:

```
./report.pdf   ->  Documents/pdf/report.pdf
./notes.md     ->  Documents/md/notes.md
./photo.jpg    ->  Documents/jpg/photo.jpg
```

[Blood](https://blood-lang.org) port of
[`extmv`](https://github.com/mikemadden42/extmv), itself a port of
[`vacuum`](https://github.com/mikemadden42/vacuum). It is non-recursive and
never overwrites. The full behavior contract is in [docs/spec.md](docs/spec.md).
Linux and macOS only.

## Usage

```
extmv [source_dir] [dest_base]
extmv -h | --help
```

`source_dir` defaults to `.`, `dest_base` to `Documents`. Behavior matches the
Rust version exactly, including its messages and exit codes; see its README or
the spec for the details (hidden files and symlinks skipped, case-preserving
extensions, no-clobber moves, crash-safe cross-filesystem copies).

## Implementation

Everything is in `main.blood`, on Blood's standard library plus a small
`extern service Sys` for the four calls std only offers with `str` paths or not
at all: the no-clobber rename (`renameat2(RENAME_NOREPLACE)` through
`syscall(2)` on Linux, `renamex_np(RENAME_EXCL)` on macOS), `faccessat` and
`fsync`. Names, paths and argv stay raw bytes throughout (`std.os.args_bytes`,
a `std.os.DirCursor`, the `*_bytes` calls), so non-UTF-8 names work. Writes to
stdout use `Stdio.write_out_no_sigpipe`, so `extmv | head` finishes the run and
exits 1 instead of dying of SIGPIPE. Those calls are raw C access, which is why
`package.blood` declares `ffi` with their symbols.

## Build and test

```sh
blood build -o extmv               # or: make
make test                          # blood test, then tests/run.sh against ./extmv
make check                         # blood check + blood lint
```

`main_tests.blood` holds the unit tests (spec §7.3); `tests/run.sh` is the
shared black-box suite. `EXTMV_OTHERFS=<dir>` points its cross-filesystem
cases at a directory on another filesystem, and `EXTMV_HEAVY_TESTS=1` adds a
512 MiB interrupted-copy case. On macOS a RAM disk provides one:

```sh
dev=$(hdiutil attach -nomount ram://1300000 | awk '{print $1}')
diskutil erasevolume ExFAT EXTMVT "$dev"     # or APFS, to check modes too
EXTMV_OTHERFS=/Volumes/EXTMVT EXTMV_HEAVY_TESTS=1 make test
hdiutil detach "$dev"
```
