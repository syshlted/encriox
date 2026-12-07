# W35 — encriox renews its lease while it holds its keys, on encri-api's contract version 4

*2026-12-06 · built on the user's word ("ok let's commit the roadmap for encriox, and start the migration to the new
contract. Let's get all of the apps on the new api version."), `ROADMAP.md`'s item 7. **Flagged for veto on four
points** (below), **all four confirmed 2026-12-07** ("I read the vetoes in W35. They all look good."). Built at every prefix from 0013, and **run on the G6** with its owner's unlock, after two rounds of
`check-lease` that waited for it in vain (below).*

#### What was built

- **The pin moves to encri-api `eea56ac`**, its master on GitHub, from `4020f8b`: contract version 4, where each app
  unlocks the vault for itself and holds a lease its use renews (encri-api L29, encri D150). AGP is 9.4.1 at both, so
  Fenix's build takes it unchanged.
- **Patch 0014 renews the browser's lease while it holds the key.** The browser reads `.encriox.key` once and asks encri
  nothing more, so its lease would lapse 15 minutes after the unlock, and encri's word of it, as of a lock, would close
  the browser (W20). `EncriKey` now renews at half the time the lease has left, 30 seconds at the least, from the
  coroutine that already waits for the lock, and closes as at a lock when encri answers that the lease has ended,
  which no renewal carries past 12 hours after the unlock. An encri below version 4 answers *unsupported*, and the
  renewal waits for the lock alone, as before.
- **encri's screens are asked for through the client's trust gate** (encri-api L30, L33): `unlockIntent` and
  `authorizationIntent` take a context and give no Intent for an encri the client does not trust, which the unlock
  answers as the vault not open, and the browser stops (W15). The unlock asks for no length: encri offers its
  default, 15 minutes, and the user may choose another.
- **The notification's Lock ends the browser's lease alone**, as version 4's `lock()` does; encri's own Lock ends every
  app's. Only the code's words changed.
- **`scripts/check-lease`**: the browser started, through encri's unlock, kept in front for as long as its first
  renewal says the lease has left and 90 seconds more, and failed if it closed, renewed fewer than twice, or is not
  among the apps encri's notification names. With `PASSPHRASES` empty it waits five minutes for the owner's unlock.

#### Measured (2026-12-06)

- **Every prefix from 0013 built** against `eea56ac`: the tip in 12 minutes, its objdir's application-services and
  two Gecko directories compiled again after the rebase, then 0013 to 0027 in turn, in 1 to 14 minutes each. The
  series' unit tests at the tip (`build test`): 226 passed and 4 skipped, the first count on 161.0, where 162.0b3's
  newer components had 248 (W34). Prefixes 0001 to 0012 do not build encri-api, and were not built again.
- **On the G6, the start reached encri's new unlock**, which said *This unlock is for encriox debug only*:
  version 4's, through the trust gate. **The lease outlived its length**: with the owner's unlock, the first renewal
  said 900 seconds were left, and `check-lease` held the browser in front 990 seconds, one process throughout, which
  renewed its lease three times and closed nothing; encri's notification said *Open to encriox debug*. In the two
  rounds before, the passphrase on file was refused (`UnlockResult.Refused`), as the spikes' brief records of the
  G6's vault, and the owner's unlock was not given within the five minutes.

#### Found and fixed

- **`monkey` started LeakCanary's screen, not the browser**, one of the debug build's two launcher entries: encri's
  unlock was asked from it. The checks start `.App`, the browser's own, as the spikes' `check-unlock` already did:
  `check-lease`, `check-plaintext`, `check-rekey` and `check-servers`.
- **The spikes' `unlock` looked for encri's button while the keyboard was going**, and found none; encri D150's screen
  moves the button, with the fingerprint button above it. It now waits a second and reads up to three times.

#### Flagged for veto

**All four confirmed by the user, 2026-12-07.**

1. **The browser renews its lease while it holds its keys**, in the background too, for the five minutes it stays open
   there (W27, W31): a lease held exactly as long as the keys, never longer, where L29's heartbeat could hold one
   without use for 12 hours.
2. **It asks for no lease length.** Its renewals keep the lease while it runs, so the length is how long the vault
   stays open to it after it stops renewing, a crash or a frozen process: 15 minutes unless the user chooses more.
3. **A renewal refused for another reason than an ended lease is tried again in 30 seconds**, not taken for a lock:
   encri's end comes as the session's, which closes the browser (W20).
4. **The notification's button still reads *Lock***, under *encriox is open*, where Encri Files' says *Lock the vault
   for Encri Files* (encri-files F14).

#### Rejected

- **A lease of 12 hours asked at the unlock**, for flag 2's reason.
- **Renewing on the browser's own use**, pages loaded or tabs opened: encri sees none of it, and the key is held
  whether or not a page is loaded.

#### Owed

- The notification's Lock with another app's lease alive, and the lease's end at 12 hours, are encri's `lock()` and
  encri's cap, checked across two apps on the G6 by encri-api's `LeasesAcrossAppsTest` (L29); not through encriox.
