# W29 — The S24 writes swapped memory to its storage, under a key that lasts one boot

*2026-11-26 · read on the user's word ("The S24 is available for testing … Background tasks that do not interfere
with the phone's user interface do not need confirmation"), over adb's shell, with nothing on its screen touched or
captured: `ROADMAP.md`'s item 6, whether a phone writes swapped memory to its storage (W27, *Unmeasured*). Nothing is
decided. One point is encri's (`open-questions.md`, *For encri*).*

#### What was read (2026-11-26, the S24)

Android 17, `CP2A.260605.016`, Samsung's `S928USQS6EZK1`, up 1 day 12 hours.

| | |
|---|---|
| Swap | one device, `zram0`: 12 GiB, `lzo-rle`. 6.85 GB swapped out, held in 1.81 GB of memory (`dumpsys meminfo`) |
| RAM Plus | on: `persist.sys.zram.ram_expand_size` 8192, and `/vendor/etc/fstab.ramplus` makes `zram0` swap, `auto_configure` |
| zram's writeback | a backing device, `/dev/block/loop41`, with `writeback_limit_enable` 1. Its `bd_stat`: none of zram's pages on it now, 79,641 written to it since the boot and 175,726 read back, in 4 KiB pages: **311 MiB written** |
| What `loop41` reads from | not readable from adb's shell: `/sys/block/loop41/loop/backing_file` is denied, as are `/proc/swaps` and `/data/per_boot` |
| When swap is turned on | `/system_ext/etc/init/perfservice.rc`: `swapon_all` only once `ro.vendor.qti.per_boot_created` is 1, which `init.rc` sets when it has made `/data/per_boot` |
| `/data/per_boot` | made again at every boot: `rm -rf /data/per_boot`, then `mkdir /data/per_boot 0710 system system encryption=Require key=per_boot_ref` (`init.rc`), a directory encrypted under a key of that boot's own, which is never stored. Android's own `mmd.rc` keeps zram's writeback file there, in `/data/per_boot/zram`, as AOSP's `fs_mgr` keeps its, `/data/per_boot/zram_swap` (not read on the phone) |

#### What it means

- **Yes: memory swapped out on the S24 reaches its flash**, 311 MiB of it in a day and a half. zram writes back idle
  pages to its backing device, compressed and not encrypted by zram itself. Any page of a process's memory can be
  among them: encri's, whose vault key is in its process, and the browser's, frozen or not. The S24 had 31 MB of
  encri's in swap when `lmkd` ended it (W27).
- **Under a key that lasts one boot**, by the order of the phone's own init scripts and Android's layout: the backing
  file's own path could not be read without root, so this is inferred, not read. Under `/data/per_boot`, what reaches
  the flash is encrypted by the kernel under the boot's key, which lives in the kernel's memory alone and is gone at a
  reboot or a power-off. Read off the flash after either, it is nothing. Read while the phone runs, it needs that key,
  which is the access that reads the process's memory directly.
- **So on the S24 swap gives a key no reader that memory did not.** A page written back stays on the flash after the
  process that held it ends, until it is written over, but only under a key that ends with the boot.

#### Unmeasured

- **The backing file's path**, which needs root.
- **The other phones**: the G6 (Android 9) and the S9 (Android 10) have no `/data/per_boot`, which came with Android
  12, and whether they write zram back at all is unread; the A20 and the S9 were not attached.
- **A phone whose writeback file is not under a boot's key**, another maker's or an older Android's: there, a key in
  swap would reach the flash under the phone's own storage encryption alone, which outlives the boot.
