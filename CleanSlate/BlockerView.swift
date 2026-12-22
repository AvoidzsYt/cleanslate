import SwiftUI
import SafariServices

final class BlockerModel: ObservableObject {
    @Published var ruleCount: Int = 0
    @Published var domainCount: Int = 0
    @Published var status: String = ""

    static let extensionID = "com.cleanslate.app.Blocker"

    init() {
        loadStats()
    }

    func loadStats() {
        guard let url = Bundle.main.url(forResource: "blockerRules", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            ruleCount = 0
            domainCount = 0
            return
        }
        ruleCount = arr.count
        // each block rule regex contains domain alternatives; count them roughly from "(" alternatives
        var total = 0
        for rule in arr {
            guard let action = rule["action"] as? [String: Any],
                  (action["type"] as? String) == "block",
                  let trigger = rule["trigger"] as? [String: Any],
                  let rf = trigger["url-filter"] as? String,
                  let open = rf.range(of: "|("),
                  let close = rf.range(of: ")([:/?#]|$)", options: .backwards) else { continue }
            let inner = rf[open.upperBound..<close.lowerBound]
            total += inner.components(separatedBy: "|").count
        }
        domainCount = total
    }

    func reloadRules() {
        status = "Reloading..."
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: BlockerModel.extensionID) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.status = "Reload failed: \(error.localizedDescription)"
                } else {
                    self.status = "Rules reloaded"
                }
            }
        }
    }
}

struct BlockerView: View {
    @StateObject private var model = BlockerModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Safari blocker") {
                    HStack {
                        Text("Rules loaded")
                        Spacer()
                        Text("\(model.ruleCount)")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Domains blocked")
                        Spacer()
                        Text("\(model.domainCount)")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Extra filters")
                        Spacer()
                        Text("YouTube / Spotify web, cookie popups")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Turn it on (one time)") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Open Settings")
                        Text("2. Safari > Extensions (iOS 18: Settings > Apps > Safari > Extensions)")
                        Text("3. Tap CleanSlate Blocker")
                        Text("4. Turn on Allow Extension")
                    }
                    .font(.subheadline)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open Settings", systemImage: "gear")
                    }
                }

                Section("Rules") {
                    Button {
                        model.reloadRules()
                    } label: {
                        Label("Reload blocker rules", systemImage: "arrow.clockwise")
                    }
                    if !model.status.isEmpty {
                        Text(model.status)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Text("Blocks ad and tracker domains, ad frames, pagead paths, cookie banners, and ad slots on YouTube and Spotify web.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("CleanSlate")
        }
    }
}
