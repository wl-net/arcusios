#!/bin/bash
# Build the i2app-CI scheme, skipping code signing
xcodebuild build \
  -workspace i2app.xcworkspace \
  -scheme i2app-CI \
  -destination 'generic/platform=iOS' \
  SWIFT_COMPILATION_MODE=singlefile \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  "$@"
