import SwiftUI

@main
struct FieldnotesApp: App {
    var body: some Scene {
        WindowGroup { PlayerStudy().preferredColorScheme(.dark) }
    }
}

struct PlayerStudy: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @State private var solid = false
    @State private var playing = false

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.06, blue: 0.13).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("FIELDNOTES    /    01").font(.caption.monospaced().bold())
                    Text("Night radio").font(.largeTitle.bold())
                    ZStack(alignment: .bottom) {
                        LinearGradient(colors: [.indigo, .pink, .orange],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        Circle().fill(.yellow.opacity(0.8)).padding(32)
                        controls.padding(16)
                    }
                    .frame(minHeight: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 32))
                    Toggle("Solid controls", isOn: $solid)
                    Text(reduceTransparency ? "Reduce Transparency is on. Controls stay solid." :
                         "Switch surfaces and try the play button. This study simulates playback.")
                        .foregroundStyle(.secondary)
                }.padding(24).frame(maxWidth: 540)
            }
        }
    }

    private var controls: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Afterglow").font(.headline)
                Text(playing ? "Playing" : "Paused").font(.subheadline)
            }
            Spacer()
            Button {
                playing.toggle()
            } label: {
                Image(systemName: playing ? "pause.fill" : "play.fill")
                    .frame(width: 48, height: 48)
                    .foregroundStyle(.black).background(.white, in: Circle())
            }.accessibilityLabel(playing ? "Pause" : "Play")
        }
        .padding(16)
        .playerSurface(solid: solid || reduceTransparency)
    }
}

extension View {
    @ViewBuilder
    func playerSurface(solid: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 24)
        if solid {
            background(Color(white: 0.10), in: shape)
        } else if #available(iOS 26.0, *) {
            glassEffect(.regular.tint(.black.opacity(0.55)), in: shape)
        } else {
            background(.thickMaterial, in: shape)
        }
    }
}
