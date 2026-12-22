# Atlas Mobile 0.1.0

Experimental iPhone shell for WhatsApp Web. Independent project, unaffiliated with Meta or WhatsApp. No included accounts, mock messages, custom server or signing credentials. This prototype does not establish compatibility with WhatsApp, iOS 27 or any signing tool. Do not use a primary account. Third-party clients can stop working or put an account at risk.

## Build on GitHub

From the extracted folder on Linux, review and run `bash start-build.sh` if you want to publish the included code and icon publicly. Requires git and an authenticated GitHub CLI account with repository and workflow permissions. The script uses a new repository called atlas-mobile. It never updates an existing repository. For a local-only Mac build, skip this step.

On GitHub open Actions → Atlas iPhone test → the run. If it succeeds, download Atlas-iPhone-unsigned under Artifacts, extract the ZIP and verify with `shasum -a 256 -c SHA256SUMS` from the extracted folder. The IPA is unsigned. Opening it from Files will not install it. Never upload Apple passwords, device pairing records or signing keys into this repository. Standard public GitHub runners are intended here. Do not enable paid runners.

## Free Apple development install with a compatible Mac

Use a current Xcode supporting your iPhone. Install XcodeGen with Homebrew, run `python3 prepare.py && xcodegen generate && open AtlasMobile.xcodeproj` in a fresh source folder. Add your Apple account in Xcode, select AtlasMobile → Signing & Capabilities → your Personal Team and set a unique bundle identifier. Connect the iPhone, select it as destination, enable Developer Mode if prompted and run. Free provisioning expires after seven days. Use the same team and bundle ID for refreshes. There is no TestFlight build. A Linux-only signing path is unverified on iOS 27.

## Test on a spare account

1. Start with your PC off and internet enabled on the phone. Open WhatsApp Web in Atlas. If it redirects, shows an unsupported browser or never loads, stop and note the exact error. Settings → disable Phone layout and reload to test the desktop view.
2. If offered, select Link with phone number. Use only the official WhatsApp app's Linked Devices screen to authorize your own session. Same-phone pairing is unverified. A QR displayed on the same phone cannot be scanned with its own camera. Never share codes, QR images or chat screenshots.
3. Use a consenting test contact. Send a short message in Atlas and have them reply while Atlas is open. Verify both ends, repeat in a test group, close and reopen Atlas and check persistence. No message delivery has been validated yet.
4. The list and speech bubble buttons switch panes. Sleep hides the view until device authentication. Set a phone passcode first. Automatic locking is optional and runs on backgrounding. Sleep is a UI lock, not a separate encrypted vault. The website can remain active underneath it.
5. Remove the linked device from official WhatsApp when finished. Also clear the local session in Atlas Settings. If locked out, revoke the linked device in WhatsApp and remove Atlas.

## Limits

Uses Apple's persistent WKWebView and a desktop browser identity. Requests only the web.whatsapp.com top-level HTTPS origin for remote pages. The layout script styles the page and switches panes using DOM selectors. Changes at WhatsApp may break it. No custom message forwarding or analytics. No background keepalive, push delivery, calls, external link handling, camera or microphone integration. Rely on the official app for notifications. Device rotation, keyboard behavior, sign-in, layout, and authentication require on-device tests. The Node test uses a mock DOM only.
