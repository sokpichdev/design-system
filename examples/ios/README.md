# iOS catalog

A small iOS 17+ app that shows every semantic token and the same sample screen in SwiftUI and UIKit.
It depends on the package in this repo (`path: ../..`), so it always reflects the current tokens.

```sh
open examples/ios/DesignSystemCatalog.xcodeproj   # then Run (⌘R) on any iPhone simulator
```

| Tab | Shows |
| --- | --- |
| Sample | A realistic screen built only from tokens (SwiftUI) |
| Colors | Every semantic color with its light and dark value |
| Type | Every typography token with its specs |
| Layout | Spacing, radius, elevation and size, drawn to scale |
| UIKit | The sample screen again in plain UIKit |

Use the slider icon to switch light/dark and preview Dynamic Type sizes.

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen).
After changing `project.yml`, run `xcodegen` in this folder and commit the regenerated project.

Screenshots for the README: `scripts/screenshots-ios.sh` (launch env `DS_TAB`, `DS_SCHEME`).
