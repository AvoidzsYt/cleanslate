import SwiftUI

struct DNSView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("System-wide DNS ad block") {
                    Text("Safari rules only cover Safari. A DNS profile blocks tracker and ad domains for every app on the phone (games, socials, browsers). It is a system setting, free, and no app has to run.")
                        .font(.subheadline)
                }

                Section("Setup") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Tap Open below (opens in Safari)")
                        Text("2. Choose the free AdGuard DNS profile")
                        Text("3. Press Download profile / Allow")
                        Text("4. Settings > Profile Downloaded > Install")
                        Text("5. Enter passcode, Install, Done")
                    }
                    .font(.subheadline)
                    if let url = URL(string: "https://adguard-dns.io/public-dns.html") {
                        Link(destination: url) {
                            Label("Open AdGuard DNS page", systemImage: "safari")
                        }
                    }
                }

                Section("Remove it any time") {
                    Text("Settings > General > VPN & Device Management > AdGuard DNS > Remove Profile. Nothing else changes on the phone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Honest limits") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Blocks: ad and tracker domains in apps and Safari. Lots of in-app ads and almost all trackers.")
                        Text("Does not block: YouTube app ads, most Spotify and Snapchat feed ads. Those come from the same servers as normal content, so domain blocking can't stop them without breaking the app.")
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("DNS Blocker")
        }
    }
}
