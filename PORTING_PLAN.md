# Mercury-Continued Porting Plan (Firefox 129.0.2 → 161.0.1)

## 1. Verified Baseline, Target & Phase 2/3 Status

| Property | Value |
| :--- | :--- |
| **Fork** | `Razor221/Mercury-Continued` |
| **Pinned Upstream Mercurial Rev** | `c6f0209c79239408bef9b3c98e9c729dcf20ec0c` (previously in `version.sh`) |
| **Verified Baseline Git Tag** | `FIREFOX_129_0_2_RELEASE` (`35cf55740317a9c545b0ca71602917530290ea86`, `129.0.2`) |
| **Target Upstream Git Tag** | `FIREFOX_161_0_1_RELEASE` (`161.0.1`) |
| **Phase 2 Modular Patches** | `patches/01-branding.patch`, `02-privacy-telemetry.patch`, `03-ui-defaults.patch`, `04-build-optimizations.patch` (all pass standalone & sequential `git apply --check`) |
| **Phase 2 Asset Overlay** | `assets/` (**71** files, **0** upstream collisions verified via `git ls-tree HEAD` on `FIREFOX_161_0_1_RELEASE`) |
| **Phase 3 Scripts & Mozconfigs** | Git-native `version.sh` + `setup.sh`, 17 audited `mozconfigs/mozconfig*`, plus new `mozconfigs/mozconfig-smoke` (no LTO, no PGO) |

### Final Audit Summary Counts (All 70 Audit Entries: Buckets 1–4 + Scripts)
| Audit Label | Buckets 1–3 | Bucket 4 & Scripts | Grand Total | Scope Covered |
| :--- | :---: | :---: | :---: | :--- |
| **`PORTED`** | **38** | **7** | **45** | 34 upstream patch entries + 4 `./assets/` groups (70 asset files) + 5 `mozconfigs/` portability/smoke items + `version.sh` & `setup.sh` |
| **`UPSTREAMED / OBSOLETE`** | **10** | **6** | **16** | Removed `Makefile.in`, `application.ini`, `firefoxaddons*`, `brand.dtd`, `bgstub.bak`, `top_sites.json`, stale `firefox.js` prefs, Pocket/FxView UI hunks, macOS SDK `14.2`, JXL gate, plus removed `mozconfig` flags (`--enable-av1`, `--enable-wasm-avx`, `--disable-gpsd`, `ac_add_options OPT_LEVEL`, WINNT GLS keyfile, redundant `MOZ_LTO=1`) |
| **`NEEDS MANUAL REVIEW`** | **7** | **2** | **9** | Unsigned add-ons, telemetry/ToU/MARS defaults, Betterfox networking, `nsHttpHandler.cpp` UA spoofing, `context.py` `-ffp-contract=fast`, `policies.json`, `mozconfigs/ga`, `mozconfigs/*` `-j16`/SIMD flags, legacy `hg` helper scripts |

---

## 2. Buckets & Phase 2 Audit Matrix

### Bucket 1: Branding & Static Assets

#### 1A. Modified Upstream Files (22 baseline files + 1 replacement `moz.build`)
| Mercury Baseline Path | `161.0.1` Target Path | Summary of Changes / Disposition | Target Destination | Phase 2 Status |
| :--- | :--- | :--- | :--- | :--- |
| `app/Makefile.in` | *(removed upstream)* | Removed in favor of `browser/app/moz.build` (`RCINCLUDE = "splash.rc"` tracks manifest dependency) | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| *(new `161.0.1` target)* | `browser/app/moz.build` | Guards `(f"{branding}/Assets.car", "Resources/Assets.car")` on macOS when `MOZ_BRANDING_DIRECTORY != "browser/branding/mercury"` | `patches/01-branding.patch` | `PORTED` |
| `app/module.ver` | `browser/app/module.ver` | Win32 PE company (`Alex313031`), copyright, and trademark strings (ISO-8859-1 `0xA9` byte preserved) | `patches/01-branding.patch` | `PORTED` |
| `app/splash.rc` | `browser/app/splash.rc` | Embeds `1 24 "mercury.exe.manifest"` resource | `patches/01-branding.patch` | `PORTED` |
| `browser/branding/branding-common.mozbuild` | `browser/branding/branding-common.mozbuild` | Adds `default22.png`, `default24.png`, `default256.png` to `FINAL_TARGET_FILES.chrome.icons.default` | `patches/01-branding.patch` | `PORTED` |
| `browser/confvars.sh` | `browser/confvars.sh` | Sets default `MOZ_BRANDING_DIRECTORY=browser/branding/mercury` | `patches/01-branding.patch` | `PORTED` |
| `browser/installer/package-manifest.in` | `browser/installer/package-manifest.in` | Packages `@RESPATH@/distribution/policies.json` | `patches/01-branding.patch` | `PORTED` |
| `browser/installer/windows/app.tag` | `browser/installer/windows/app.tag` | 7-Zip SFX installer title changed from `"Mozilla Firefox"` to `"Mercury"` | `patches/01-branding.patch` | `PORTED` |
| `browser/installer/windows/nsis/uninstaller.nsi` | `browser/installer/windows/nsis/uninstaller.nsi` | Clears `URLUninstallSurvey ""` and comments out the 4 `MUI_FINISHPAGE_SHOWREADME*` lines | `patches/01-branding.patch` | `PORTED` |
| `browser/locales/en-US/browser/aboutDialog.ftl` | `browser/locales/en-US/browser/aboutDialog.ftl` | Updates `community-2` credit string (`Alex313031` and `Mozilla`) | `patches/01-branding.patch` | `PORTED` |
| `browser/locales/en-US/chrome/overrides/appstrings.properties` | `browser/locales/en-US/chrome/overrides/appstrings.properties` | Replaces `Firefox` with `Mercury` across all 12 `161.0.1` strings (`clientSocketMisconfiguration` & `blockedByCORP` updated cleanly) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-fenix-nightly.svg` | `devtools/client/themes/images/aboutdebugging-fenix-nightly.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-fenix.svg` | `devtools/client/themes/images/aboutdebugging-fenix.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-firefox-aurora.svg` | `devtools/client/themes/images/aboutdebugging-firefox-aurora.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-firefox-beta.svg` | `devtools/client/themes/images/aboutdebugging-firefox-beta.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-firefox-logo.svg` | `devtools/client/themes/images/aboutdebugging-firefox-logo.svg` | Custom SVG icon styling (Mercury logo, LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-firefox-nightly.svg` | `devtools/client/themes/images/aboutdebugging-firefox-nightly.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `devtools/client/themes/images/aboutdebugging-firefox-release.svg` | `devtools/client/themes/images/aboutdebugging-firefox-release.svg` | Custom SVG icon styling (LF normalized) | `patches/01-branding.patch` | `PORTED` |
| `ipc/app/module.ver` | `ipc/app/module.ver` | `WIN32_MODULE_COMPANYNAME=Alex313031` (upstream CRLF preserved) | `patches/01-branding.patch` | `PORTED` |
| `other-licenses/7zstub/firefox/resource.rc` | `other-licenses/7zstub/firefox/resource.rc` | Rebrands 7zstub strings, sets min OS text to Windows 10, points `IDI_ICON` to `../../../browser/branding/mercury/7zstub/setup.ico` (CRLF preserved) | `patches/01-branding.patch` | `PORTED` |
| `other-licenses/7zstub/firefox/7zSD.ARM64.sfx` | `browser/branding/mercury/7zstub/7zSD.ARM64.sfx` | Relocated to collision-free path under `assets/` and wired in `browser/moz.configure` (`nsis_sfx_module`) | `assets/browser/branding/mercury/7zstub/` | `PORTED` |
| `other-licenses/7zstub/firefox/7zSD.Win32.sfx` | `browser/branding/mercury/7zstub/7zSD.Win32.sfx` | Relocated to collision-free path under `assets/` and wired in `browser/moz.configure` (`nsis_sfx_module`) | `assets/browser/branding/mercury/7zstub/` | `PORTED` |
| `other-licenses/7zstub/firefox/setup.ico` | `browser/branding/mercury/7zstub/setup.ico` | Relocated to collision-free path under `assets/` and referenced by `resource.rc` | `assets/browser/branding/mercury/7zstub/` | `PORTED` |

#### 1B. Mercury-Only Tree-Overlaid Assets (70 baseline files → 69 collision-free files in `./assets/` incl. `policies/`)
| Mercury Path(s) | `161.0.1` Target Path | Count | Disposition & Notes | Target Destination | Phase 2 Status |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `app/application.ini` | *(unused)* | 1 | File header states unused by Gecko; `build/application.ini.in` generates runtime `application.ini` | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `app/mercury.exe.manifest` | `browser/app/mercury.exe.manifest` | 1 | Windows application manifest (`Mercury`, LF normalized) | `assets/browser/app/mercury.exe.manifest` | `PORTED` |
| `build/codename.txt` | `build/codename.txt` | 1 | Contains `hydrargyrum` (LF normalized) | `assets/build/codename.txt` | `PORTED` |
| `browser/components/newtab/data/content/tippytop/{favicons/firefoxaddons.ico, images/firefoxaddons@2x.png}` | *(moved to `browser/components/topsites/content/tippytop/`)* | 2 | `addons.mozilla.org` icons are already shipped upstream (`addons-mozilla@2x.png` / `addons-mozilla.png`) | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `browser/branding/mercury/locales/en-US/brand.dtd` | *(removed upstream)* | 1 | Mozilla removed `.dtd` localization in `161.0.1` (`locales/jar.mn` updated to drop it) | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `browser/branding/mercury/stubinstaller/bgstub.bak` | *(unused backup)* | 1 | Stale installer background backup image | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `browser/branding/mercury/**` (+ `document_pdf.svg`) | `browser/branding/mercury/**` | 64 | Remaining 63 branding files + `content/document_pdf.svg` copied from `161.0.1` `unofficial` & registered in `content/jar.mn` | `assets/browser/branding/mercury/**` | `PORTED` |

---

### Bucket 2: Preferences, Policies & Privacy Defaults

#### 2A. Non-`firefox.js` Upstream Files (3 baseline files)
| Mercury Baseline Path | `161.0.1` Target Path | Disposition & Notes | Target Destination | Phase 2 Status |
| :--- | :--- | :--- | :--- | :--- |
| `browser/base/content/default-bookmarks.html` | `browser/base/content/default-bookmarks.html` | Adds `#define mercury_icon` and Mercury bookmarks while preserving `161.0.1`'s CSP `<meta>` header | `patches/03-ui-defaults.patch` | `PORTED` |
| `browser/components/newtab/data/content/tippytop/top_sites.json` | `browser/components/topsites/content/tippytop/top_sites.json` | Relocated upstream AND `addons.mozilla.org` is already present natively in `161.0.1` | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `browser/components/newtab/lib/DefaultSites.sys.mjs` | `browser/extensions/newtab/lib/DefaultSites.sys.mjs` | Relocated to `browser/extensions/newtab/lib/`; `""`, `"CA"`, `"PL"`, `"RU"` already include `addons.mozilla.org` upstream — adapted `"US"` to include `addons.mozilla.org` | `patches/03-ui-defaults.patch` | `PORTED` |

#### 2B. `browser/app/profile/firefox.js` Audited Hunk Groups
| Hunk Group | Exact Preferences / Disposition | Target Destination | Phase 2 Status |
| :--- | :--- | :--- | :--- |
| **Unsigned Add-ons** | `extensions.langpacks.signatures.required = false`, `xpinstall.signatures.required = false` (weakens extension signing check; matches Mercury policy in `docs/PATCHES.md`) | `patches/02-privacy-telemetry.patch` | `NEEDS MANUAL REVIEW` |
| **Privacy, Telemetry, ToU, MARS & Contile** | `privacy.donottrackheader.enabled = true`, `privacy.globalprivacycontrol.enabled = true`, `datareporting.{healthreport,usage}.uploadEnabled = false`, `browser.attribution.enabled = false`, `browser.search.serpEventTelemetry*.enabled = false`, `browser.urlbar.searchEngagementTelemetry.enabled = false`, `app.update.auto = false`, `general.useragent.compatMode.firefox = true`, `browser.urlbar.suggest.yelp* = false`, `browser.topsites.contile.enabled = false`, `termsofuse.bypassNotification = true` (`MOZILLA_OFFICIAL`), `unifiedAds.{tiles,spocs}.enabled = false`, `discoverystream.* = false`, `telemetry.privatePing.enabled = false`, `identity.fxaccounts.telemetry.* = false`, `toolkit.telemetry.* = false`, `app.normandy.enabled = false`, `browser.discovery.enabled = false` | `patches/02-privacy-telemetry.patch` | `NEEDS MANUAL REVIEW` |
| **Betterfox Networking & Prefetch** | `network.buffer.cache.{size=262144,count=128}`, `network.http.max-connections=1800`, `max-persistent-connections-per-server=10`, `max-urgent-start-excessive-connections-per-host=5`, `network.websocket.max-connections=400`, `network.http.pacing.requests.enabled=false`, `network.dnsCacheEntries=10000`, `network.dnsCacheExpiration=86400`, `network.ssl_tokens_cache_capacity=20480`, `network.http.speculative-parallel-limit=0`, `network.dns.disablePrefetch=true`, `network.prefetch-next=false` | `patches/02-privacy-telemetry.patch` | `NEEDS MANUAL REVIEW` |
| **UI, Media, Graphics & UX Defaults** | `general.autoScroll = true`, `media.autoplay.block-webaudio = false`, `media.eme.enabled = true`, `browser.tabs.firefox-view = false`, `newtabpage.activity-stream` sponsored/topstories/highlights `false` (`topSitesRows = 2`), `layers.acceleration.force-enabled = true`, `general.smoothScroll = true`, Linux `widget.gtk.overlay-scrollbars.enabled = false`, `thanksURL = "https://thorium.rocks/mercury"`, `services.sync.prefs.sync.browser.offline-apps.notify = true`, non-regressive Betterfox gfx/media/paint (`nglayout.initialpaint.delay*=0`, `gfx.canvas.accelerated.cache-size=512`, `skia-font-cache-size=20`, `media.memory_cache_max_size=65536`, `cache_readahead_limit=7200`, `cache_resume_threshold=3600`, `image.mem.decode_bytes_at_a_time=32768`), `browser.shell.*` default-browser/PDF prompts `false`, `browser.startup.page = 3`, `warnOnQuitShortcut = false`, `trimURLs = false`, `altClickSave = true`, `tabClipWidth = 100`, `tabMinWidth = 50`, `unloadOnLowMemory = true`, `allow_transparent_browser = true`, `mousewheel.*`, `backspace_action = 0`, `sessionstore.*`, `aboutConfig.showWarning = false`, `bookmarks.visibility = "always"`, `fxaccounts.toolbar.* = false`, `devtools.command-button-experimental-prefs.enabled = true`, `showViewImageInfo = true` | `patches/03-ui-defaults.patch` | `PORTED` |
| **Removed, Upstreamed & Regressive Prefs** | Dropped: Pocket (`extensions.pocket.*`, `browser.pocket.enabled`, `urlbar.suggest.pocket`, `includePocket`, `saveToPocketCard`, `sendToPocket`, `spocTopsitesPlacement`, `spocs.personalized`, `personalization.enabled`, `onboardingExperience.dismissed`, `merino-provider.enabled`), Shopping (`browser.shopping.experience2023.*`), removed legacy telemetry (`colorway-migration`, `certerrors/protectionspopup/app_menu.recordEventTelemetry`, `toolkit.telemetry.{enabled,updatePing.enabled}`, `ping-centre.telemetry`, `pioneer-new-studies-available`, `discovery.containers.enabled`, `contile.sov.enabled`), `urlbar.trimHttps` Nightly guard (already `false`), removed/always-on gates (`image.{jxl,avif}.enabled`, `layout.css.{has-selector,grid-template-masonry-value}.enabled`, `dom.enable_web_task_scheduling`, `content.notify.interval`, `network.predictor.*`), hardcoded v19 `browser.uiCustomization.state` (current `kVersion = 28`), and regressive caps (`gfx.canvas.accelerated.cache-items=4096` < `161.0.1` `8192`; `network.dns.max_high_priority_threads=8` < `161.0.1` `40`) | *(dropped)* | `UPSTREAMED / OBSOLETE` |

#### 2C. Mercury-Only Policies & API Key Files (3 baseline files)
| Mercury Baseline Path | `161.0.1` Target Path | Disposition & Notes | Target Destination | Phase 2 Status |
| :--- | :--- | :--- | :--- | :--- |
| `policies/moz.build` | `policies/moz.build` | Installs `policies.json` into `FINAL_TARGET_FILES.distribution` | `assets/policies/moz.build` | `PORTED` |
| `policies/policies.json` | `policies/policies.json` | Updated stale `ublock_origin-1.59.0.xpi` URL to `https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi`; review `Install` policy and legacy `@search.mozilla.org` `Uninstall` IDs | `assets/policies/policies.json` | `NEEDS MANUAL REVIEW` |
| `mozconfigs/ga` | `ga` | Committed Google Location/SafeBrowsing API key (`AIza...`); review whether to inject via CI secret or keep placeholder in Phase 3 | `mozconfigs/ga` *(deferred to Phase 3)* | `NEEDS MANUAL REVIEW` |

---

### Bucket 3: C++ / JS / Build System Patches

| Mercury Baseline Path | `161.0.1` Target Path | Exact Hunk Audit & Disposition | Target Destination | Phase 2 Status |
| :--- | :--- | :--- | :--- | :--- |
| `app/nsBrowserApp.cpp` | `browser/app/nsBrowserApp.cpp` | `MessageBoxW` title `"Firefox"` → `"Mercury"` | `patches/01-branding.patch` | `PORTED` |
| `netwerk/protocol/http/nsHttpHandler.cpp` | `netwerk/protocol/http/nsHttpHandler.cpp` | Forces `bool isFirefox = true;` in `BuildUserAgent()` so `Firefox/<ver>` compat token is always emitted (privacy/compat trade-off) | `patches/02-privacy-telemetry.patch` | `NEEDS MANUAL REVIEW` |
| `browser/components/customizableui/CustomizableUI.sys.mjs` (Navbar & Proton Home) | `browser/components/customizableui/CustomizableUI.sys.mjs` | Restores `home-button`, `developer-button`, and `unified-extensions-button` in `AREA_NAVBAR` while preserving `161.0.1`'s `vertical-spacer` & conditional buttons; drops `currentVersion < 1` `home-button` stripping | `patches/03-ui-defaults.patch` | `PORTED` |
| `browser/components/customizableui/CustomizableUI.sys.mjs` (Pocket & FxView) | `browser/components/customizableui/CustomizableUI.sys.mjs` | Upstream `161.0.1` already removed `save-to-pocket-button` (v23) and removed `firefox-view-button` from `AREA_TABSTRIP` (v25) | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `moz.build` | `moz.build` | Appends `DIRS += ["policies"]` at EOF | `patches/04-build-optimizations.patch` | `PORTED` |
| `browser/moz.configure` (Branding & 7zstub) | `browser/moz.configure` | Sets `MOZ_APP_VENDOR = "Alex313031"`, `MOZ_APP_UA_NAME = "Mercury"`, and `MOZ_APP_PROFILE = "mercury"` via `imply_option`, and points `nsis_sfx_module` to `browser/branding/mercury/7zstub/7zSD.{ARM64,Win32}.sfx` | `patches/01-branding.patch` | `PORTED` |
| `browser/moz.configure` (Telemetry / Normandy / Downgrade) | `browser/moz.configure` | Sets `MOZ_SERVICES_HEALTHREPORT`, `MOZ_BLOCK_PROFILE_DOWNGRADE`, `MOZ_NORMANDY` to `False` | `patches/02-privacy-telemetry.patch` | `PORTED` |
| `build/application.ini.in` | `build/application.ini.in` | Hardcodes `CodeName=hydrargyrum` | `patches/01-branding.patch` | `PORTED` |
| `build/moz.configure/lto-pgo.configure` | `build/moz.configure/lto-pgo.configure` | Raises LTO `-import-instr-limit` from `10` to `30` on `clang-cl`, `Darwin`, and `clang` branches | `patches/04-build-optimizations.patch` | `PORTED` |
| `build/moz.configure/toolchain.configure` (Optimize, Linker, SIMD) | `build/moz.configure/toolchain.configure` | Adapted to refactored `moz_optimize_flags` (`-O2` → `-O3` for Linux/WINNT), `-Wl,-O0` → `-Wl,-O3`, plus `SSE3_FLAGS`, `SSE4_1_FLAGS`, `AES_FLAGS`, `AVX_FLAGS` | `patches/04-build-optimizations.patch` | `PORTED` |
| `build/moz.configure/toolchain.configure` (`mac_sdk_min_version`) | `build/moz.configure/toolchain.configure` | `161.0.1` requires macOS SDK `"26.5"`; lowering to `"14.2"` would break macOS builds | *(dropped)* | `UPSTREAMED / OBSOLETE` |
| `mozconfigs/context.py` | `python/mozbuild/mozbuild/frontend/context.py` | Changes default `CompileFlags` `-ffp-contract=off` → `-ffp-contract=fast` (global FMA rounding change; needs review) | `patches/04-build-optimizations.patch` | `NEEDS MANUAL REVIEW` |
| `testing/profiles/profileserver/user.js` | `testing/profiles/profileserver/user.js` | Appends `user_pref("gfx.webrender.software", true);` for PGO profiling stability | `patches/04-build-optimizations.patch` | `PORTED` |
| `toolkit/moz.configure` | `toolkit/moz.configure` | Upstream `161.0.1` already removed the `milestone.is_nightly` gate on `--disable-jxl` | *(dropped)* | `UPSTREAMED / OBSOLETE` |

---

### Bucket 4: Compiler Flags (`mozconfigs/` — Phase 3 Audit Against `161.0.1`)

All 50 unique `ac_add_options` / env options across the 17 existing `mozconfigs/mozconfig*` files were audited against `FIREFOX_161_0_1_RELEASE` (`moz.configure`, `toolkit/moz.configure`, `browser/moz.configure`, `js/moz.configure`, `build/moz.configure/*.configure`).

| Item / Option | Affected Files | `161.0.1` Audit Finding & Remediation | Phase 3 Status |
| :--- | :--- | :--- | :--- |
| `--enable-av1` | All 17 `mozconfig*` | Removed from `toolkit/moz.configure` (AV1/`dav1d` is built unconditionally; only `--with-system-av1` exists) — removed | `UPSTREAMED / OBSOLETE` |
| `--enable-wasm-avx` | 10 `mozconfig*` (+4 commented) | Removed from `js/moz.configure` — removed | `UPSTREAMED / OBSOLETE` |
| `--disable-gpsd` | All 6 Linux `mozconfig*` | Removed from `toolkit/moz.configure` — removed | `UPSTREAMED / OBSOLETE` |
| `ac_add_options OPT_LEVEL="3"` | 15 non-debug `mozconfig*` | Undeclared in `moz.configure` (`RUSTC_OPT_LEVEL` is declared in `rust.configure`, `OPT_LEVEL` is env-only) — removed `ac_add_options` line, kept `export OPT_LEVEL="3"` | `UPSTREAMED / OBSOLETE` |
| `--with-google-location-service-api-keyfile` (WINNT) | All 7 `mozconfig-win*` | Gated out for `WINNT`/`Android` in `toolkit/moz.configure` (`when=target.os not in ("Android", "WINNT")`) — removed from Windows configs | `UPSTREAMED / OBSOLETE` |
| Redundant `MOZ_LTO=1` | 15 non-debug `mozconfig*` | `--enable-lto` already uses `env="MOZ_LTO"` with `choices=("full", "thin", "cross")` — removed redundant `export MOZ_LTO=1` / `ac_add_options MOZ_LTO=1` | `UPSTREAMED / OBSOLETE` |
| Portable `--with-l10n-base` | All 17 `mozconfig*` | Replaced hardcoded `C:\mozilla-source\...` and `$PWD/...` with `@TOPSRCDIR@/browser/locales/en-US` | `PORTED` |
| Guarded `$topsrcdir/ga` keyfiles | All 17 `mozconfig*` | Wrapped `--with-google-*-api-keyfile=@TOPSRCDIR@/ga` in `if test -f "$topsrcdir/ga"; then ... fi` so secretless CI builds succeed | `PORTED` |
| Portable `$MACOS_SDK_DIR` | `mozconfig-macos-{x64,arm64}-cross` | Replaced `/home/alex/temp/MacOSX.sdk` with conditional `if test -n "$MACOS_SDK_DIR"; then ... fi` | `PORTED` |
| Portable `WIN32_REDIST_DIR` & cleanup | `mozconfig-win-debug` + all 17 | Replaced hardcoded VS `14.38.33130` path with env comment; removed `#-app=/home/alex/bin/Mercury/application.ini` | `PORTED` |
| `mozconfigs/mozconfig-smoke` | `mozconfigs/mozconfig-smoke` *(new)* | Added clean CI smoke config (no LTO, no PGO, OS-adaptive Linux/Windows flags, `--enable-optimize="-O2"`) | `PORTED` |
| `MOZ_MAKE_FLAGS` & ISA/PGO flags | 17 `mozconfig*` | Hardcoded `-j16`/`-j5`, `MOZ_PGO=1`, and `-march=x86-64-v3`/`-mavx`/`POLLY` kept for release targets; verify on GitHub Actions runners | `NEEDS MANUAL REVIEW` |

---

## 3. Phase 3 Build Scripts & Verification

| Script / File | Summary of Phase 3 Changes | Phase 3 Status |
| :--- | :--- | :--- |
| `version.sh` | Rewritten without `hg`; pins `FIREFOX_VERSION="161.0.1"` / `FIREFOX_TAG="FIREFOX_161_0_1_RELEASE"` on GitHub, supports sourcing (`FX_SRC_DIR`) and `--no-bootstrap` | `PORTED` |
| `setup.sh` | Rewritten with `set -euo pipefail`; fetches/resets `FIREFOX_161_0_1_RELEASE`, overlays `./assets/`, stages optional `ga`, runs `git apply --check` + `git apply` on `./patches/*.patch`, installs selected `mozconfig` (incl. `--smoke`) | `PORTED` |
| Legacy `hg` helper scripts (`bootstrap.sh`, `tot.sh`, `revert.sh`, `infra/.hgrc`) | Still reference `hg` / `mozilla-unified` (outside Phase 3 rewrite scope; audit or retire after CI smoke pass) | `NEEDS MANUAL REVIEW` |

### Verification Results (`FIREFOX_161_0_1_RELEASE`)
- **Sparse checkout (`../.port-cache/fx-161`)**: `38` files checked out at `FIREFOX_161_0_1_RELEASE`, reset clean after verification (`git reset --hard HEAD && git clean -fdx`).
- **Asset collision test (`./assets/`)**: `71` files checked with `git ls-tree HEAD` against full `FIREFOX_161_0_1_RELEASE` tree → **0 collisions**.
- **Patch & `setup.sh --smoke` checks**: Verified `bash -n` on `version.sh` and `setup.sh`, end-to-end `setup.sh --smoke` against sparse `../.port-cache/fx-161`, and standalone `git apply --check` across all 4 `./patches/*.patch` (`exit 0`, **0** `.rej` or `.orig` files).
