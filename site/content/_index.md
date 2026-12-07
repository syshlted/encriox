+++
title = "encriox"
+++

encriox is a web browser for Android, built from Firefox's source code, that works with **encri**, a file vault for
Android. What the browser keeps on your phone is locked in the vault with the rest of your files.

## What it does

- **It opens with your vault.** encriox asks encri to unlock the vault when it starts, and closes when the vault is
  locked.
- **What it saves is encrypted.** Your history, bookmarks, saved passwords, cards and addresses, and open tabs are
  encrypted on your phone, under a key kept in the vault.
- **Downloads go into the vault**, whole or not at all.
- **It sends us nothing.** encriox has no telemetry, no crash reporting and no accounts. The
  [privacy notice](privacy/) says what it does contact, and why.

## Getting it

encriox is still being built, and has no release yet. It will be published on Google Play, and needs encri installed
with a vault.

Its source is on [GitHub](https://github.com/syshlted/encriox): a series of changes to each Firefox release. Problems
and questions go to its [issues](https://github.com/syshlted/encriox/issues).
