# W28 — The series builds again, a sealed database whose header is damaged is damage, a repair stopped once its copy is whole is finished, and a page's tag says less than W22 said

*2026-11-26 · fixed on the user's word ("Add any bugs to your to-do list and fix them in this session if possible"),
after an audit of the series the same day, which listed four of the five in `ROADMAP.md`'s *Bugs*; the fifth was
found by fixing them. **Flagged for veto on five points** (below).*

#### Found

1. **The series had not built since 2026-11-25** (S2). The rename of that day (`d2f8779`, the repository named
   encriox in the patches too) changed a comment in libsqlite3-sys's `build.rs`, which patch 0004 gives a flag, and not
   the file's SHA-256 in the crate's `.cargo-checksum.json`. Cargo refuses a vendored crate whose files differ from its
   checksums, *the listed checksum of … has changed*, so every prefix from 0004 on failed to build, and so did
   obfsvfs's host tests. Stage 3's patch 0010 carries the same change. Found when the host tests were run for the
   fixes below.
2. **A sealed database whose header is damaged was asked about as stored unencrypted** (S2). obfsvfs's `check` took a
   database for one in the clear when its first bytes did not say 8 KiB pages and 32 reserved bytes, before it read
   any page: those bytes are in the clear and under no tag, and a byte changed among them made a sealed `places.sqlite`
   one in the clear, which W25's prompt offers for deletion.
3. **A repair stopped between its two last steps lost what the damaged database's log held** (S3). `repair` deleted the
   damaged database's log, its index and its journal, then moved the copy into place: stopped between, the copy was
   left whole as `.repair` and the damaged database without its log, and the next repair began by deleting `.repair`.
4. **W22 said each page's GCM tag says the file is whole** (S4). A tag says that a page is one sealed under the key and
   changed in nothing since; not where in the file it belongs, nor that it is the newest copy of it. A page put back
   from an older copy of the file opens, and so does one moved to another page's place, until SQLite finds the tree
   it breaks. Page 1's first 32 bytes are under no tag at all.
5. **`scripts/build` built whatever the checkout held** (S4): a series changed since the checkout was made, or a change
   in the checkout never written out, was built without a word, and what was measured was not the series.

#### Fixed

- **Patch 0004**: `build.rs`'s checksum as the file is, `c0af03ec…`.
- **Patch 0005**:
  - `check` answers *damaged*, never *in the clear*, for a database whose header says it is in the clear and one of
    whose pages carries the key's check (`sealed_under` in obfsvfs, which reads each 8 KiB page's check). `repair` no
    longer refuses such a database as one in the clear: it leaves it to its open, which obfsvfs refuses as one in the
    clear opened with a key, so it fails with nothing changed, and the user keeps or deletes it as *damaged*.
  - `repair` names its copy `.repaired` once it is whole and closed, and syncs the directory, before anything of the
    damaged database goes; then deletes the damaged database's log, its index and its journal, and moves the copy into
    place. `check` and `repair` each begin by finishing a `.repaired` they find so: a repair stopped after its copy
    was whole is finished, never begun again.
  - Two tests, which failed before the fix: a sealed database with its page size's or its reserved bytes' byte
    changed checks as damaged, its repair is not refused as in the clear, and nothing changes; and a damaged database
    whose repair stopped once its copy was whole, its log gone, checks as opening with every row its log held.
- **`scripts/build`** warns when the checkout's series is not `patches/`, compared by `git patch-id --stable`, or the
  checkout holds a change not committed. A warning, not a refusal: each prefix of the series is built in turn (W26).
- **W22**, amended in place: what a tag says.

#### Measured (2026-11-26, this machine)

- **obfsvfs's host tests** (`check-obfsvfs-host`): with the checksum right and the fixes not yet made, 23 passed and
  the two new failed, *InTheClear* for *Damaged* and *Damaged* for *Opens*; with the fixes, all 25 passed.
- **Every prefix from 0004 to the tip built** at 160.0 (`scripts/build`; the release alone and the first three
  prefixes are unchanged): 0004 in 60 minutes, as configure ran again and every one of Gecko's objects was compiled
  again, since `config.status` was older than `.mozconfig.json`, which keeps the environment of the build before;
  then 0005 in 5, 0006 in 4 and the tip, 0007, in 1. Each prefix warned that the checkout was not `patches/`, and the
  tip did not.

#### Flagged for veto

1. **`check` finishes a stopped repair**: it moves `.repaired` into place before it reads anything, which changes the
   database's files, where W25's check changed nothing but the log's index. It is the repair the user asked for,
   finished; without it, the prompt would ask again about a database whose log is gone.
2. **A sealed database whose header is damaged is not repaired**: SQLite reads the page size and the reserved bytes
   from the header, so its recovery cannot read such a database, and the user is offered *Keep* and *Delete* alone.
   Serving the header's constant bytes, the same in every sealed database, in place of damaged ones would let it be
   repaired; not done.
3. **Under another key, a sealed database whose header is damaged is still in the clear**: no page carries that key's
   check, and another key's check cannot be told from a database's own bytes where one in the clear keeps them. It
   needs two rare things at once, and W6 keeps the key from changing.
4. **A page's place is not sealed with it.** Its page number as associated data would tell a page moved within the
   file, at the cost of reading the log's frame header for each of the log's pages; it would not tell an older copy
   of a page put back, which only a counter kept outside the file could. Recorded as a limit, not changed.
5. **The build's warning is not a refusal**, as above.

#### Rejected

- **Deleting the damaged database's log after the copy is moved into place**, which would leave no time without it:
  SQLite would read the damaged database's log into the copy, as its own.
- **Refusing to repair a database whose `.repair` is found**, rather than finishing a `.repaired`: a `.repair` is a copy
  that may not be whole, and the damaged database still has its log, so beginning again loses nothing.
