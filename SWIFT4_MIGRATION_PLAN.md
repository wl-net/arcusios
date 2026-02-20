# Swift 4 Migration Plan

## Context
The project currently uses Swift 3.0, which Xcode 10.1 no longer fully supports. We need to upgrade to Swift 4.2 (the version shipped with Xcode 10.1) so the project can build. This involves updating the project build settings, pod dependencies, and fixing Swift language changes across ~1,400 Swift files.

## Strategy
Use **Swift 4.2** (not 4.0) since that's what Xcode 10.1 ships with. Enable `SWIFT_SWIFT3_OBJC_INFERENCE = On` temporarily to get building without having to audit all 240+ NSObject subclasses for `@objc` annotations upfront.

---

## Step 1: Update Podfile

**File:** `i2app/Podfile`

- Change platform from `ios, '8.0'` to `ios, '10.0'`
- Update pod versions:
  - `RxSwift` → `'~> 4.5'` (was unpinned, resolved to 3.6.1)
  - `RxCocoa` → `'~> 4.5'` (was unpinned)
  - `RxSwiftExt` → `'3.4.0'` (was 2.5.1)
  - `RxDataSources` → `'3.1.0'` (was 2.0.2)
  - `CryptoSwift` → `'0.15.0'` (was 0.12.0)
  - `SwiftLint` → `'0.29.4'` (was 0.18.1)
  - `CocoaLumberjack/Swift` → `'~>3.5.0'` (was ~>3.4.1)
  - `MZDownloadManager` → `'3.5'` (was 3.0)
- Keep unchanged: PureLayout, SWRevealViewController, SocketRocket, Reachability, SSKeychain, PromiseKit, SDWebImage, Proposer, Locksmith (all ObjC or already compatible)
- Add `SWIFT_VERSION = '4.2'` override in `post_install` block for all pod targets

## Step 2: Update Cornea.podspec

**File:** `i2app/CorneaPod/Cornea.podspec`

- Change `s.swift_version` from `'3.2'` to `'4.2'`
- Change `s.ios.deployment_target` from `'8.0'` to `'10.0'`
- Update `Starscream` dependency from `'3.0.6'` to `'3.1.1'`
- Update `RxSwiftExt` dependency from `'2.5.1'` to `'3.4.0'`

## Step 3: Update Xcode project settings

**File:** `i2app/i2app.xcodeproj/project.pbxproj`

- Change `SWIFT_VERSION = 3.0` to `SWIFT_VERSION = 4.2` (lines 12100 and 12138, Debug + Release)
- Add `SWIFT_SWIFT3_OBJC_INFERENCE = On` to both Debug and Release build configurations (temporary compatibility for @objc inference)

## Step 4: Run `pod install`

- Delete `Podfile.lock` and `Pods/` directory
- Run `pod install` to fetch updated pod versions
- Resolve any dependency conflicts

## Step 5: Fix `.characters` usage (2 files in app code)

- `CorneaPod/Cornea/Classes/Generated/Capabilities/PersonCapability.swift:416` — `currentPin.characters.count` → `currentPin.count`
- `CorneaPod/Cornea/Classes/Client Message Response/HttpRequest.swift:160` — `payload.characters.count` → `payload.count`

## Step 6: Fix `addDisposableTo` → `disposed(by:)` (61 occurrences in 33 files)

RxSwift 4.x removed `addDisposableTo`. Find-and-replace:
- `.addDisposableTo(` → `.disposed(by: `

## Step 7: Fix `shareReplay()` (6 app files)

RxSwift 4.x renamed this. Replace:
- `.shareReplay(1)` → `.share(replay: 1, scope: .whileConnected)`

Files: `WSSConfigureNetworkViewController.swift`, `BLEListViewController.swift`, `BLEPairingAvailabilityViewController.swift`, `BLEPairingAvailableNetworksViewController.swift`, `BLEPairingConfigureNetworkViewController.swift`, `BLEPairingDeviceDiscoveryViewController.swift`

## Step 8: Fix `.substring()` calls (6 app files)

Swift 4 deprecates String.substring methods:
- `.substring(from: idx)` → `String(str[idx...])`
- `.substring(to: idx)` → `String(str[..<idx])`
- `.substring(with: range)` → `String(str[range])`

Files: `PhoneNumberMasking.swift`, `WSSPostPairingScheduler.swift`, `RuleModel+Extension.swift`, `ArcusBLEViewModel.swift`, `CameraLocalStreamingPresenter.swift`, `SwannSmartSwitchPairingRequest.swift`

## Step 9: Build, fix remaining errors iteratively

- Attempt a build and fix remaining compilation errors
- Likely issues: RxDataSources API changes, additional @objc needs, any other Swift 4 deprecations
- The `SWIFT_SWIFT3_OBJC_INFERENCE = On` flag will handle most @objc issues as warnings rather than errors

## Verification

- Clean build with Xcode 10.1 (`xcodebuild clean build`)
- Run existing tests in `i2appTests/`
- Verify no runtime crashes from missing @objc on #selector targets
