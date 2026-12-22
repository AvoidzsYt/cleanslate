import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            BlockerView()
                .tabItem { Label("Blocker", systemImage: "shield.lefthalf.filled") }
            DNSView()
                .tabItem { Label("DNS", systemImage: "network") }
            BatteryView()
                .tabItem { Label("Battery", systemImage: "battery.75percent") }
        }
        .preferredColorScheme(.dark)
    }
}
