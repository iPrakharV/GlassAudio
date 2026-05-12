import GlassAudioCore
import SwiftUI

struct ContentView: View {
    var store: GlassAudioStore
    @SceneStorage("selectedSourceID") private var selectedSourceID: String?

    private var selectedID: UUID? {
        get { selectedSourceID.flatMap(UUID.init(uuidString:)) }
        nonmutating set { selectedSourceID = newValue?.uuidString }
    }

    var body: some View {
        NavigationSplitView {
            SourceSidebar(
                sources: store.sources,
                selectedID: Binding(
                    get: { selectedID },
                    set: { selectedID = $0 }
                )
            )
            .navigationSplitViewColumnWidth(min: 220, ideal: 260)
        } detail: {
            DetailView(
                store: store,
                selectedSource: store.source(id: selectedID)
            )
        }
        .frame(minWidth: 920, minHeight: 620)
        .toolbar {
            ToolbarItemGroup {
                Picker("Profile", selection: Binding(
                    get: { store.selectedProfileID },
                    set: { profileID in Task { await store.selectProfile(profileID) } }
                )) {
                    ForEach(store.profiles) { profile in
                        Label(profile.name, systemImage: profile.symbolName)
                            .tag(profile.id)
                    }
                }
                .labelsHidden()
                .frame(width: 180)

                Button {
                    Task { await store.refresh() }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }

            ToolbarSpacer(.fixed)

            ToolbarItemGroup {
                RecordingButton(store: store)

                Button {
                    store.setDuckingEnabled(!store.isDuckingEnabled)
                } label: {
                    Label("Ducking", systemImage: store.isDuckingEnabled ? "arrow.down.forward.and.arrow.up.backward" : "speaker.slash")
                }
                .tint(store.isDuckingEnabled ? .accentColor : .secondary)
            }
        }
    }
}
