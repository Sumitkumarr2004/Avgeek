import SwiftUI

struct ContentView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {

            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "airplane.path.dotted")
                }
                .tag(0)

            NavigationStack {
                GlossaryView()
            }
            .tabItem {
                Label("Glossary", systemImage: "textformat.abc")
            }
            .tag(1)
        }
        .tint(AeroTheme.skyBlue)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
