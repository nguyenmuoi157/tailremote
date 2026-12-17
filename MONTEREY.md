# Monterey Intel compatibility build (experimental)

The branch `monterey-intel` targets macOS 12.3+ on Intel x86_64, using Apple's ScreenCaptureKit for display video. GitHub Actions packages an ad-hoc signed app, ZIP and DMG; it is not Developer ID signed or notarized. The CI verifies the Mach-O architecture, deployment target, and code signature, not runtime behavior on Monterey. Use Screen Recording and Accessibility permissions to test remote desktop on your own Mac.

On macOS 12, system audio capture, launch at login and the privileged lock-screen helper are unavailable. Upstream automatic updates are disabled to prevent replacement with an incompatible binary. Hardware encoding and virtual displays depend on the host hardware and need real-machine verification. The fork retains the upstream AGPL-3.0 license.
