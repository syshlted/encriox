# W31 — The foreground service keeps a browser in the background from being frozen, and it closes after five minutes; one the vault's key reaches in the background had none, and now starts from the first window

*2026-11-26 · built and measured on the user's word ("The S24 is available for testing, but I am actively using it,
so alert me and wait for my confirmation before running any foreground tasks on the device", then, asked, "Yes, both
now"; and for the G6, "That folder"): `ROADMAP.md`'s item 6, W27's foreground service and its close after five minutes,
in the spike first. **Flagged for veto on three points** (below).*

#### What was built (stage 3's patches 0019 and 0020)

- **0019**: while the spike holds the vault's keys it keeps a foreground service of its own, `EncriHoldService`, of
  Android's special-use type, with a notification whose Lock button locks the vault through the session for every
  app, as encri's own Lock does. After five minutes with no window of the browser's started it closes as at a lock
  (W20). The close runs once, whichever comes first.
- **0020**, the fix of what 0019's first run found (below): the service starts from the browser's first window, before
  the vault's key comes, and is kept; a process that holds the keys in the background without it closes at once; and
  each close logs why it closes. Written after the runs below, which ran 0019, and built once encriox's series had
  (W30), in 5 minutes. encriox's 0014 carries the same code, and its build showed it on the G6 (W30): its first window
  started the service before the vault's key came.
- **`check-frozen hold` and `holdlock`**: `before`'s start and page, the service and its notification looked for, then
  the home screen; `hold` follows the processes until the close, and reads the page back; `holdlock` waits for the
  owner's tap on Lock. A test phone's passphrase on file is typed into encri's unlock (`encri-screen`, which
  `check-unlock` now shares); the gate's answers wait a minute.

#### Measured (2026-11-26)

| | |
|---|---|
| The S24, the first `hold` | stopped in its setup: the vault's key came 257 ms into a gate's start, before its window, and Android refused the service, `ForegroundServiceStartNotAllowedException`; the gate's own answer took 32 seconds, past the check's 30 |
| The S24, the second `hold` | the service in the foreground, `isForeground=true`, from the page's window; its owner swiped the browser's window away 17:52:49.37, before the check's minute in front ended, so the check stopped, and its processes were followed by hand: none frozen at any check for five minutes; **closed 17:57:49.43, 300.05 s after it went to the background**, every process of the session but Gecko's crash helper gone in 0.34 s |
| The S24, `holdlock` | no tap on Lock reached the browser in its five minutes, so the check failed, and **the close came again, 300.01 s after the home screen**, the service stopped 0.35 s after |
| The G6, `hold` (Android 9, no freezer) | the service in the foreground and its notification listed; **closed 300.01 s after it went to the background**, every process gone 0.6 s later, out of the recent apps; the page's six stores read back |
| Gecko's crash helper | on the S24 it outlived the session, frozen 10 s after it, and was still there 8 minutes later; it holds no page and no key (W20) |

**So**: a browser kept by the service is not frozen in the background, and its close after five minutes comes on time
and keeps what its page wrote. **The Lock button is unmeasured**: no tap reached it.

#### Found

1. **The service could not start where the key came in the background** (fixed by 0020). A start of the browser
   while encri's own unlock is in front, or a process started with no window, holds the keys with nothing to keep
   Android from freezing it, which is what W27 decided against. encriox's patch 0014 carries the fix.
2. **The close logged "the vault locked" for a close after five minutes** too (fixed by 0020).
3. **The spike is named "Firefox Fenix" in the recent apps**, as Fenix's debug build is, and its owner closed it there
   taking it for another browser. encriox's own build is named encriox (W30).
4. **The check counted no notification**: the phone's grep takes no `\|`. Fixed in `check-frozen`.

#### Flagged for veto

1. **The service from the browser's first window, before the vault opens**, and its notification while it runs: "the
   browser is open", where 0019 said the vault was open.
2. **A close at once** for a process that holds the keys in the background without the service.
3. **The G6's spike let into the vault's one folder**, `encri import 2026-11-24`, Encri Backup's restore test's, where
   it keeps `encriox.key` and its downloads (the user's word).

#### Unmeasured

- **The Lock button**: a tap on it, and the close at once that a lock of the vault brings.
- **0020 under the spike's checks**: its code ran in encriox's build alone (W30).
- **A start of the browser with encri's unlock in front** under 0020, the case its first run found.
