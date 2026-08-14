import SwiftUI
import SpriteKit

struct ContentView: View {
    var body: some View {
        SpriteView(scene: MenuScene(size: UIScreen.main.bounds.size))
            .ignoresSafeArea()
            .statusBar(hidden: true)
    }
}
