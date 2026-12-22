# CleanSlate (iPhone 11, iOS 18)

Sideload-only iOS app (not App Store): Safari content blocker + DNS blocker guide + real battery/storage panel.

- **Blocker tab**: loads 9,211 Safari content-blocker rules covering 91,974 ad/tracker domains (StevenBlack unified hosts list), pagead paths, cookie banner hiding, YouTube web ad slots/endpoints and Spotify web ad slots. One-time on: Settings > Apps > Safari > Extensions > CleanSlate Blocker > Allow.
- **DNS tab**: guide + link to the free AdGuard DNS profile (blocks tracker/ad domains for all apps; limits stated honestly).
- **Battery tab**: live battery %, state, Low Power Mode, thermal state, free/total storage, plus real battery/smoothness tips. No fake "boost" toggles.

## Build the IPA (free, no Mac needed)

1. Make a GitHub account, create a new empty repo, e.g. `cleanslate`.
2. Upload the contents of this folder (`ios_slate`) to the repo `main` branch.
3. Repo > Actions > "Build CleanSlate IPA" > Run workflow (runs on GitHub's Mac, ~3-5 min).
4. Open the finished run > download artifact `CleanSlate-ipa` -> unzip -> `CleanSlate.ipa`.

## Install on the iPhone

1. Plug the iPhone into the PC (already paired; Apple drivers + Sideloadly installed).
2. Open Sideloadly, drag `CleanSlate.ipa`, enter your Apple ID (free), press Start.
3. First time on iOS 18: Settings > Privacy & Security > Developer Mode > on, restart.
4. Trust: if asked, Settings > General > VPN & Device Management > trust your Apple ID cert.
5. Turn on the blocker: Settings > Apps > Safari > Extensions > CleanSlate Blocker > Allow.

Free Apple ID signs for 7 days. Sideloadly auto-refresh daemon (or SideStore) keeps it resigned; paid Apple Developer ($99/yr) lasts a year per renew.
