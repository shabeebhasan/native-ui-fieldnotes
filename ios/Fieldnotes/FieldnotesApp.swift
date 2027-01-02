import SwiftUI

@main
struct FieldnotesApp: App {
    var body: some Scene {
        WindowGroup { Lab().preferredColorScheme(.dark) }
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

import PhotosUI
import ImageIO

let titles = [1:"Night radio", 2:"Liquid controls", 4:"Clear controls", 5:"Saved selection",
              6:"Adaptive library", 7:"Cover studio", 8:"1,000 episodes", 12:"Update scope", 13:"Room for words", 15:"Empty or filtered?", 17:"Keep the last track visible", 18:"Saffron delivery", 23:"A steady ticket total", 25:"New Year receipts", 27:"Cover crop"]
let albums = ["Afterglow","Blue hour","Low tide","First light","Night train","Sundial"]

struct Lab: View {
    @State private var selected = Int(ProcessInfo.processInfo.environment["LAB"] ?? "")
    var body: some View {
        if selected == 6 {
            VStack {
                Button("All studies") { selected = nil }.tint(.mint)
                AdaptiveLibrary()
            }
        } else { library }
    }

    var library: some View {
        NavigationStack {
            if let id = selected {
                Group {
                    if id == 1 { PlayerStudy() }
                    else if id == 13 { FitStudy() }
                    else if id == 15 { LibrarySearchStudy() }
                    else if id == 17 { BottomBarStudy() }
                    else if id == 25 { ReceiptYearStudy() }
                    else if id == 27 { CoverCropStudy() }
                    else if id == 23 { TicketStudy() }
                    else if id == 18 { SaffronRide().toolbar(recording ? .hidden : .visible, for: .navigationBar) }

                    else { Experiment(id: id) }
                }
                .toolbar { Button("All studies") { selected = nil } }
            } else {
                List(titles.keys.sorted(), id: \.self) { id in
                    Button(String(format: "%02d   ", id) + titles[id]!) { selected = id }
                }.navigationTitle("Fieldnotes")
            }
        }.tint(.mint)
    }
}

struct Cover: View {
    let index: Int
    var body: some View {
        ZStack {
            LinearGradient(colors: [[Color.indigo,.pink],[.blue,.teal],[.purple,.orange]][index % 3],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                let d = min(geo.size.width, geo.size.height)
                ZStack {
                    Circle().fill(.yellow.opacity(0.92)).frame(width: d * 0.68)
                    ForEach(0..<8) { i in
                        Circle().stroke(.white.opacity(0.6), lineWidth: 1)
                            .frame(width: d * (0.4 + Double(i) * 0.11))
                            .offset(x: d * 0.24, y: d * 0.25)
                    }
                }.frame(width: geo.size.width, height: geo.size.height)
            }
        }.clipped().accessibilityHidden(true)
    }
}

struct AdaptiveLibrary: View {
    @SceneStorage("library.selection") var selection: Int?
    var body: some View {
        NavigationSplitView {
            List(albums.indices, id: \.self, selection: $selection) { i in
                NavigationLink(value: i) { Label(albums[i], systemImage: "waveform") }
            }.navigationTitle("Library")
        } detail: {
            if let i = selection, albums.indices.contains(i) {
                VStack { Cover(index: i).aspectRatio(1,contentMode: .fit)
                    Text(albums[i]).font(.title) }.padding()
            } else { Text("Select an album") }
        }.task {
            if recording {
                for i in 0..<12 {
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                    selection = i.isMultiple(of: 2) ? 2 : nil
                }
            }
        }
    }
}

let recording = ProcessInfo.processInfo.environment["CAPTURE"] == "1"

struct Experiment: View {
    let id: Int
    @SceneStorage("album") private var album = 0
    @AppStorage("favorite") private var favorite = -1
    @State private var open = false
    @State private var marked = false
    @State private var picker: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var message = "Select an image or try the sample artwork."
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.accessibilityReduceTransparency) var opaque
    @Namespace private var namespace

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(String(format:"FIELDNOTES    /    %02d",id)).font(.caption.monospaced().bold()).foregroundStyle(.mint)
            Text(titles[id]!).font(.largeTitle.bold())
            if id == 8 || id == 12 { EpisodeFeed(scopeStudy: id == 12) }
            else {
                ScrollView {
                    VStack(spacing: 22) {
                        ZStack(alignment: .bottom) {
                            if let photo {
                                Image(uiImage: photo).resizable().scaledToFit()
                            } else { Cover(index: id == 5 ? album : (open ? 1 : 0)).frame(height: 300) }
                            if id == 2 { glassButtons.padding(24) }
                            if id == 4 {
                                Button { open.toggle() } label: {
                                    Label(open ? "Pause" : "Play", systemImage: open ? "pause.fill" : "play.fill")
                                        .font(.title2.bold()).frame(maxWidth: .infinity,minHeight: 54)
                                }.foregroundStyle(.white).playerSurface(solid: opaque || marked).padding()
                            }
                        }.clipShape(RoundedRectangle(cornerRadius: 28))
                        if id == 2 {
                            Text(marked ? "Saved to your library" : (open ? "Tap the bookmark to save." : "Expand the menu to save this album."))
                            Toggle("Wide spacing",isOn: $markedSpacing)
                        } else if id == 4 {
                            Toggle("Solid controls",isOn: $marked)
                            Text(opaque ? "Reduce Transparency is on" : "The button announces its next action.")
                        } else if id == 5 {
                            Text(albums[album]).font(.title2.bold())
                            Button("Next album") { advance() }
                            Button(favorite == album ? "Remove favorite" : "Save favorite") {
                                favorite = favorite == album ? -1 : album
                            }
                            Text("Saved across launches · " + (albums.indices.contains(favorite) ? albums[favorite] : "None"))
                        } else {
                            PhotosPicker("Choose photo", selection: $picker, matching: .images)
                            Button("Preview sample cover") { photo = nil; picker = nil; open.toggle(); message = "Built-in artwork" }
                            Text(message)
                        }
                    }.buttonStyle(.bordered)
                }
            }
        }.padding(22).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(red:0.035,green:0.065,blue:0.11).ignoresSafeArea())
            .task(id: picker) {
                guard let item = picker else { return }
                message = "Loading…"
                do {
                    guard let data = try await item.loadTransferable(type: Data.self),
                          let thumbnail = await Self.thumbnail(data) else { throw CocoaError(.fileReadCorruptFile) }
                    try Task.checkCancellation()
                    photo = UIImage(cgImage: thumbnail)
                    message = "Preview ready"
                } catch { if !Task.isCancelled { message = "Could not load this image. Try another." } }
            }
            .task {
                guard recording else { return }
                for _ in 0..<20 {
                    do { try await Task.sleep(for: .seconds(1.5)) } catch { return }
                    if id == 5 { advance(); favorite = album }
                    else if id == 2 { expand() }
                    else if id == 7 { open.toggle(); message = "Built-in artwork" }
                    else { expand(); marked.toggle() }
                }
            }
    }
    @State private var markedSpacing = false
    func advance() { album = (album + 1) % albums.count }
    func expand() { withAnimation(reduceMotion ? nil : .spring()) { open.toggle() } }
    @ViewBuilder var glassButtons: some View {
        if #available(iOS 26, *) {
            GlassEffectContainer(spacing: 34) {
                HStack(spacing: markedSpacing ? 50 : 12) {
                    if open {
                        Button { marked.toggle() } label: {
                            Image(systemName: marked ? "bookmark.fill" : "bookmark").frame(width:44,height:44)
                        }.accessibilityLabel(marked ? "Remove bookmark" : "Bookmark")
                            .glassEffectID("save", in: namespace)
                    }
                    Button { expand() } label: {
                        Image(systemName: open ? "xmark" : "plus").frame(width:44,height:44)
                    }.accessibilityLabel(open ? "Close" : "Expand")
                        .glassEffectID("menu", in: namespace)
                }.buttonStyle(.glass).tint(.black)
            }
        } else {
            Button(marked ? "Unsave" : "Save") { marked.toggle() }.buttonStyle(.borderedProminent)
        }
    }
    nonisolated static func thumbnail(_ data: Data) async -> CGImage? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(src,0,[
            kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true,
            kCGImageSourceThumbnailMaxPixelSize:960
        ] as CFDictionary)
    }
}

final class Playback: ObservableObject { @Published var tick = 0 }
struct Meter: View {
    @ObservedObject var clock: Playback
    var body: some View { Text("Elapsed  ·  \(clock.tick) s").monospacedDigit() }
}
struct EpisodeFeed: View {
    let scopeStudy: Bool
    @State private var clock = Playback()
    @State private var broad = false
    var body: some View {
        VStack {
            if scopeStudy {
                Toggle("Observe in parent",isOn:$broad)
                if broad { ParentFeed(clock: clock) }
                else { Meter(clock:clock); Rows() }
            } else {
                Toggle("Build all rows",isOn:$broad)
                Rows(eager:broad)
            }
        }.task {
            guard scopeStudy else { return }
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                clock.tick += 1
                if recording && clock.tick.isMultiple(of: 3) { broad.toggle() }
            }
        }
    }
}
struct ParentFeed: View {
    @ObservedObject var clock: Playback
    var body: some View { Text("Elapsed  ·  \(clock.tick) s"); Rows() }
}
struct Rows: View {
    var eager = false
    var items: some View {
        ForEach(0..<1000,id: \.self) { i in
            HStack {
                Cover(index:i).frame(width:54,height:54).clipShape(RoundedRectangle(cornerRadius:10))
                Text(albums[i % albums.count]).bold()
                Spacer()
                Text(String(format:"#%04d",i+1)).font(.caption.monospaced()).foregroundStyle(.mint)
            }.padding(.vertical,5).id(i)
        }
    }
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if eager { VStack { items } } else { LazyVStack { items } }
            }.task {
                if recording {
                    for target in stride(from: 6, through: 100, by: 6) {
                        do { try await Task.sleep(for:.seconds(1.5)) } catch { return }
                        withAnimation { proxy.scrollTo(target,anchor:.top) }
                    }
                }
            }
        }
    }
}

struct FitStudy: View {
    @State private var width = 320.0
    @State private var longTitle = false
    @State private var saved = false

    private var title: String {
        longTitle ? "Afterglow · Live at the old observatory" : "Afterglow"
    }

    private var bookmark: some View {
        Button { saved.toggle() } label: {
            Label(saved ? "Saved" : "Save", systemImage: saved ? "bookmark.fill" : "bookmark")
                .font(.subheadline.bold()).padding(.horizontal, 12).frame(minHeight: 44)
                .background(Color.mint, in: Capsule()).foregroundStyle(.black)
        }
    }

    private var panel: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                Text(title).lineLimit(1)
                bookmark
            }
            .fixedSize(horizontal: true, vertical: false)

            VStack(alignment: .leading, spacing: 12) {
                Text(title).fixedSize(horizontal: false, vertical: true)
                bookmark
            }
        }
        .font(.headline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 20))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("FIELDNOTES    /    13").font(.caption.monospaced().bold()).foregroundStyle(.mint)
                Text("Room for words").font(.largeTitle.bold())
                VStack(spacing: 12) {
                    Cover(index: longTitle ? 1 : 0).frame(height: 152)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    panel
                }.frame(maxWidth: width).frame(maxWidth: .infinity)
                Text("Width limit  ·  \(Int(width)) pt").font(.subheadline.monospaced())
                Slider(value: $width, in: 170...340, step: 10)
                    .accessibilityLabel("Panel width limit")
                Toggle("Long album title", isOn: $longTitle)
                Text("Save the album, then narrow the panel. The same action moves below the title.")
                    .font(.callout).foregroundStyle(.secondary)
            }.padding(22)
        }
        .background(Color(red: 0.035, green: 0.065, blue: 0.11).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<6 {
                for (limit, long, mark) in [(330.0,false,false),(330.0,false,true),
                                             (190.0,false,true),(330.0,true,true),(330.0,false,true)] {
                    width = limit
                    longTitle = long
                    saved = mark
                    do { try await Task.sleep(for: .seconds(1.6)) } catch { return }
                }
            }
        }
    }
}

enum LibraryResult: Equatable {
    case emptyLibrary
    case noMatches(String)
    case matches([Int])

    static func resolve(_ titles: [String], query: String) -> LibraryResult {
        guard !titles.isEmpty else { return .emptyLibrary }
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let ids = titles.indices.filter {
            term.isEmpty || titles[$0].localizedCaseInsensitiveContains(term)
        }
        return ids.isEmpty ? .noMatches(term) : .matches(ids)
    }
}

struct LibrarySearchStudy: View {
    @State private var containsAlbums = true
    @State private var query = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("FIELDNOTES    /    15").font(.caption.monospaced().bold()).foregroundStyle(.mint)
                Text("Record shelf").font(.largeTitle.bold())
                TextField("Find an album", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Find an album")
                Toggle("Include sample albums", isOn: $containsAlbums)
                Divider()
                switch LibraryResult.resolve(containsAlbums ? albums : [], query: query) {
                case .emptyLibrary:
                    VStack(spacing: 16) {
                        Image(systemName: "square.stack.3d.up").font(.largeTitle).foregroundStyle(.mint)
                        Text("Your shelf is empty").font(.title2.bold())
                        Text("Add the sample collection to start browsing.")
                            .foregroundStyle(.secondary)
                        Button("Add sample albums") {
                            containsAlbums = true
                            query = ""
                        }.buttonStyle(.borderedProminent)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity).padding(.top, 32)
                case .noMatches(let term):
                    VStack(spacing: 12) {
                        if #available(iOS 17.0, *) {
                            ContentUnavailableView.search(text: term)
                        } else {
                            Text("No matches for “\(term)”").font(.headline)
                        }
                        Button("Clear search") { query = "" }.buttonStyle(.bordered)
                    }.frame(maxWidth: .infinity).padding(.top, 16)
                case .matches(let ids):
                    ForEach(ids, id: \.self) { index in
                        HStack(spacing: 14) {
                            Cover(index: index).frame(width: 58, height: 58)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            Text(albums[index]).font(.headline)
                        }
                    }
                }
            }.padding(22)
        }
        .background(Color(red: 0.035, green: 0.065, blue: 0.11).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<16 {
                for (loaded, input) in [(true,""),(true,"blue"),(true,"cobalt"),(false,"cobalt")] {
                    containsAlbums = loaded
                    query = input
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                }
            }
        }
    }
}

struct BottomBarStudy: View {
    enum Mode: String, CaseIterable {
        case overlay = "Overlay", inset = "Inset", expanded = "Tall inset"
    }
    @State private var mode = Mode.inset
    @State private var saved = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("FIELDNOTES    /    17").font(.caption.monospaced().bold()).foregroundStyle(.mint)
            Text("End of the queue").font(.largeTitle.bold())
            Picker("Bar placement", selection: $mode) {
                ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            Text("Can you reach Sundial, track 12?").foregroundStyle(.secondary)
            ScrollViewReader { proxy in
                Group {
                    if mode == .overlay {
                        tracks.overlay(alignment: .bottom) { bar }
                    } else {
                        tracks.safeAreaInset(edge: .bottom, spacing: 0) { bar }
                    }
                }
                .task(id: mode) {
                    do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                    proxy.scrollTo(11, anchor: .bottom)
                }
            }
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .padding(20)
        .background(Color(red: 0.035, green: 0.065, blue: 0.11).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<20 {
                for next in Mode.allCases {
                    mode = next
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                }
            }
        }
    }

    private var tracks: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<12, id: \.self) { i in
                    HStack(spacing: 12) {
                        Text(String(format: "%02d", i + 1)).font(.caption.monospaced())
                        Cover(index: i % albums.count).frame(width: 40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        Text(albums[i % albums.count]).font(.headline)
                        Spacer()
                        if i == 11 { Text("END").font(.caption.bold()) }
                    }
                    .padding(14)
                    .foregroundStyle(i == 11 ? Color.mint : Color.white)
                    .background(Color.mint.opacity(i == 11 ? 0.15 : 0))
                    .id(i)
                }
            }
        }
    }

    private var bar: some View {
        VStack(alignment: .leading, spacing: 12) {
            if mode == .expanded {
                Text("Side B").font(.title2.bold())
                Text("Tracks 7–12  ·  Evening session")
            }
            Button(saved ? "Remove saved queue" : "Save queue") { saved.toggle() }
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(.black).font(.headline)
        }
        .padding(12).foregroundStyle(.black)
        .background(Color.mint)
    }
}

struct SaffronRide: View {
    @State private var start = Date()
    @State private var banked = 0.0
    @State private var paused = false
    private let ink = Color(red: 0.14, green: 0.12, blue: 0.19)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0/60, paused: paused)) { frame in
            let t = banked + (paused ? 0 : max(0, frame.date.timeIntervalSince(start)))
            let progress = (t / 14).truncatingRemainder(dividingBy: 1)
            GeometryReader { geo in
                let scale = geo.size.width / 390
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        scene(t).scaleEffect(scale, anchor: .topLeading)
                            .frame(width: geo.size.width, height: 420 * scale, alignment: .topLeading)
                        VStack(alignment: .leading, spacing: 18) {
                            HStack {
                                Text("ORDER  #0812").tracking(2)
                                Spacer()
                                Text(paused ? "PAUSED" : "●  ON THE WAY").foregroundStyle(Color(red: 0.05,green: 0.42,blue: 0.33))
                            }.font(.caption.bold())
                            Text("Dinner’s rolling.").font(.system(size: 35, weight: .heavy, design: .rounded))
                            Text("Margherita  ×  1     /     Basil soda  ×  2").foregroundStyle(ink.opacity(0.7))
                            ProgressView(value: progress).tint(.orange).scaleEffect(x: 1, y: 2)
                            HStack { Text("Forno"); Spacer(); Text("Olive Street") }.font(.subheadline.bold())
                            Button {
                                if paused { start = Date() } else { banked = t }
                                paused.toggle()
                            } label: {
                                Text(paused ? "Resume ride   ▶" : "Pause ride   Ⅱ").bold()
                                    .frame(maxWidth: .infinity, minHeight: 56)
                                    .background(ink, in: Capsule()).foregroundStyle(.white)
                            }
                        }.padding(25)
                    }
                }
            }
            .foregroundStyle(ink).background(Color(red: 1,green: 0.975,blue: 0.92)).ignoresSafeArea()
        }
    }

    private static let sprites = ["sky", "town", "street", "rider", "wheel", "scarf", "shadow"]
        .reduce(into: [String: UIImage]()) { cache, name in
            if let url = Bundle.main.url(forResource: name, withExtension: "png") {
                cache[name] = UIImage(contentsOfFile: url.path)
            }
        }

    private func sprite(_ name: String) -> Image {
        guard let image = Self.sprites[name] else {
            assertionFailure("Missing Saffron resource: \(name)")
            return Image(systemName: "photo")
        }
        return Image(uiImage: image).renderingMode(.original)
    }

    private func scene(_ t: Double) -> some View {
        let d = t * 155
        let bounce = 1.65 * sin(d / 12)
        return ZStack(alignment: .topLeading) {
            sprite("sky").resizable().frame(width: 390,height: 420)
            ForEach(0..<2) { i in
                sprite("town").resizable().frame(width: 780,height: 420)
                    .offset(x: Double(i)*780 - (d * 0.24).truncatingRemainder(dividingBy: 780))
            }
            ForEach(0..<2) { i in
                sprite("street").resizable().frame(width: 780,height: 420)
                    .offset(x: Double(i)*780 - d.truncatingRemainder(dividingBy: 780))
            }
            sprite("shadow").resizable().frame(width: 270,height: 20).offset(x: 58,y: 368)
            ForEach([93,236],id: \.self) { x in
                sprite("wheel").resizable().frame(width: 60,height: 60)
                    .rotationEffect(.radians(d/30)).offset(x: CGFloat(x),y: 317)
            }
            sprite("scarf").resizable().frame(width: 76,height: 28)
                .rotationEffect(.degrees(7*sin(t*10)),anchor: .trailing).offset(x: 88,y: 184+bounce)
            sprite("rider").resizable().frame(width: 390,height: 420).offset(y: bounce)
            Text("Saffron.").font(.system(size: 30,weight: .black,design: .rounded)).offset(x: 24,y: 61)
            Text("SWIFTUI   /   01").font(.caption.monospaced().bold()).offset(x: 258,y: 76)
        }.frame(width: 390,height: 420,alignment: .topLeading).clipped().accessibilityHidden(true)
    }
}

private struct TicketOrder {
    private(set) var count = 9
    var total: Int { count * 11 }
    mutating func setQuantity(_ value: Int) {
        count = min(12, max(1, value))
    }
}

private struct TicketStudy: View {
    @State private var order = TicketOrder()
    @State private var reserved = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("FIELDNOTES    /    23").font(.caption.monospaced().bold()).foregroundStyle(.mint)
                Text("A steady total").font(.largeTitle.bold())
                Picker("Price alignment", selection: $reserved) {
                    Text("Centered").tag(false)
                    Text("Reserved").tag(true)
                }.pickerStyle(.segmented)
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Image(systemName: "moon.stars.fill").foregroundStyle(.yellow)
                        Text("Midnight cinema").font(.title2.bold())
                        Spacer()
                    }
                    Text("ROOFTOP    /    SCREEN  02").font(.caption.monospaced().bold())
                    Rectangle().fill(.clear).frame(height: 1)
                        .overlay { LineDivider().stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 5])) }
                        .foregroundStyle(.white.opacity(0.6))
                    Text("TOTAL   ·   USD").font(.caption.bold()).foregroundStyle(.mint)
                    HStack(spacing: 6) {
                        Spacer(minLength: 0)
                        price
                        Rectangle().fill(.orange).frame(width: 3)
                        Spacer(minLength: 0)
                    }
                    Text("\(order.count) × $11 admission").font(.headline.monospacedDigit())
                }
                .padding(24)
                .background(LinearGradient(colors: [Color.indigo.opacity(0.8), Color(red: 0.09, green: 0.13, blue: 0.24)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 24))
                Stepper("Tickets  \(order.count)", value: Binding(get: { order.count },
                        set: { order.setQuantity($0) }), in: 1...12).font(.headline)
                Text(reserved ? "The last digit stays beside the orange line." :
                     "Go from 9 to 10 tickets. Watch the gap on the right.")
                    .foregroundStyle(.secondary)
                Button("Reset to 9 tickets") { order.setQuantity(9) }.buttonStyle(.bordered)
            }.padding(24).frame(maxWidth: 540)
        }
        .background(Color(red: 0.045, green: 0.06, blue: 0.1).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<14 {
                for (quantity, fixed) in [(9, false), (10, false), (9, true), (10, true)] {
                    reserved = fixed
                    order.setQuantity(quantity)
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                }
            }
        }
    }

    private var price: some View {
        Text("$132").hidden().accessibilityHidden(true)
            .overlay(alignment: reserved ? .trailing : .center) {
                let total = order.total
                if #available(iOS 17, *), reserved, !reduceMotion {
                    Text("$\(total)")
                        .contentTransition(.numericText(value: Double(total)))
                        .animation(.easeInOut(duration: 0.35), value: total)
                } else {
                    Text("$\(total)")
                }
            }
            .font(.system(size: 68, weight: .bold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

private struct LineDivider: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: rect.width, y: 0))
        }
    }
}

private enum ReceiptDay: Int, CaseIterable {
    case january, monday, december

    var iso: String {
        switch self {
        case .january: return "2027-01-01"
        case .monday: return "2027-01-04"
        case .december: return "2024-12-30"
        }
    }

    func export(weekYear: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: iso) else { return "Invalid date" }
        formatter.dateFormat = weekYear ? "YYYY-MM-dd" : "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

private struct ReceiptYearStudy: View {
    @State private var day = ReceiptDay.january
    @State private var weekYear = true
    private let ink = Color(red: 0.06, green: 0.13, blue: 0.19)

    var body: some View {
        let output = day.export(weekYear: weekYear)
        let matches = output == day.iso
        let accent = matches ? Color.mint : Color.orange
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("FIELDNOTES    /    25").font(.caption.monospaced().bold()).foregroundStyle(.mint)
                Text("The wrong year?").font(.largeTitle.bold())
                Picker("Receipt date", selection: $day) {
                    Text("Jan 1").tag(ReceiptDay.january)
                    Text("Jan 4").tag(ReceiptDay.monday)
                    Text("Dec 30").tag(ReceiptDay.december)
                }.pickerStyle(.segmented)
                VStack(alignment: .leading, spacing: 16) {
                    Label("Pier Books   /   Receipt", systemImage: "book.closed.fill").font(.headline)
                    Divider().overlay(ink.opacity(0.2))
                    Text("Purchase date").font(.subheadline)
                    Text(day.iso).font(.title.monospaced().bold())
                    Text("Exported date").font(.subheadline)
                    Text(output).font(.system(.largeTitle, design: .monospaced).bold())
                        .lineLimit(1).minimumScaleFactor(0.65)
                    Label(matches ? "Dates match" : "Wrong year",
                          systemImage: matches ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.headline).padding(10)
                        .background(accent, in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(22).frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(ink).background(Color(red: 1, green: 0.97, blue: 0.88),
                                                  in: RoundedRectangle(cornerRadius: 20))
                Picker("Export pattern", selection: $weekYear) {
                    Text("Week year").tag(true)
                    Text("Calendar year").tag(false)
                }.pickerStyle(.segmented)
                Text(weekYear ? "YYYY-MM-dd" : "yyyy-MM-dd")
                    .font(.title2.monospaced().bold()).foregroundStyle(accent)
                    .accessibilityLabel(weekYear ? "Uppercase Y, week year" : "Lowercase y, calendar year")
                Text("ISO calendar in UTC. Try both patterns on January 1, then compare January 4.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }.padding(24).frame(maxWidth: 520)
        }
        .background(Color(red: 0.035, green: 0.08, blue: 0.13).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<14 {
                for sample in [ReceiptDay.january, .december] {
                    for flag in [true, false] {
                        day = sample
                        weekYear = flag
                        do { try await Task.sleep(for: .seconds(2)) } catch { return }
                    }
                }
            }
        }
    }
}

private struct CoverCropStudy: View {
    enum Mode: String, CaseIterable {
        case overflow = "Fill", crop = "Crop", fit = "Fit"
    }

    @State private var mode = Mode.overflow
    @State private var wide = false

    // One original 2:1 bitmap. The sun and sail are outside the middle square.
    static let coast = UIGraphicsImageRenderer(size: CGSize(width: 480, height: 240)).image { canvas in
        let c = canvas.cgContext
        func ink(_ hex: Int) -> CGColor {
            UIColor(red: CGFloat(hex >> 16) / 255, green: CGFloat(hex >> 8 & 255) / 255,
                    blue: CGFloat(hex & 255) / 255, alpha: 1).cgColor
        }
        func shape(_ hex: Int, _ points: [(Int, Int)]) {
            c.setFillColor(ink(hex))
            c.addLines(between: points.map { CGPoint(x: $0.0, y: $0.1) })
            c.closePath()
            c.fillPath()
        }
        c.setFillColor(ink(0xff9273))
        c.fill(CGRect(x: 0, y: 0, width: 480, height: 240))
        c.setFillColor(ink(0xffecac))
        c.fillEllipse(in: CGRect(x: 28, y: 20, width: 84, height: 84))
        shape(0xb85264, [(0,122),(52,88),(93,103),(174,47),(266,124),(381,65),(480,102),(480,165),(0,165)])
        shape(0x493d68, [(0,143),(91,119),(144,136),(275,25),(368,122),(480,94),(480,175),(0,175)])
        shape(0xffe7cc, [(224,68),(275,25),(316,68),(278,53),(262,63),(254,54)])
        shape(0x163551, [(0,152),(165,116),(224,136),(268,105),(341,137),(480,70),(480,162),(0,162)])
        c.setFillColor(ink(0x26a6a9))
        c.fill(CGRect(x: 0, y: 153, width: 480, height: 87))
        shape(0x17748a, [(108,153),(254,223),(372,153)])
        shape(0x102f48, [(0,179),(115,188),(210,240),(0,240)])
        for x in stride(from: 5, through: 122, by: 18) {
            shape(0x102f48, [(x-18,196),(x,84+x/2+x%23),(x+18,196)])
        }
        shape(0xfff0d1, [(395,175),(425,104),(425,175)])
        shape(0xffb55a, [(430,175),(430,121),(454,175)])
        shape(0x12304c, [(389,181),(462,181),(449,193),(400,193)])
        for (x, y, w) in [(27,161,68),(158,173,85),(284,188,34),(352,208,96),(249,225,57)] {
            c.setFillColor(ink(0xffe4b2))
            c.fill(CGRect(x: x, y: y, width: w, height: 3))
        }
    }

    @ViewBuilder
    private func thumbnail(width: CGFloat, height: CGFloat) -> some View {
        let art = Image(uiImage: Self.coast).resizable()
        switch mode {
        case .overflow:
            art.scaledToFill().frame(width: width, height: height)
        case .crop:
            art.scaledToFill().frame(width: width, height: height).clipped()
        case .fit:
            art.scaledToFit().frame(width: width, height: height)
        }
    }

    private var result: String {
        if wide { return "Same ratio. All three modes show the entire image." }
        switch mode {
        case .overflow: return "The sun and sail cross the white border."
        case .crop: return "Only the center mountain remains. The edges are cropped."
        case .fit: return "Both landmarks fit. The square has space above and below."
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                Text("FIELDNOTES    /    27").font(.caption.monospaced().bold()).foregroundStyle(.mint)
                Text("Cover crop").font(.largeTitle.bold())
                HStack {
                    Text("North Sound").font(.headline)
                    Spacer()
                    Text(wide ? "2:1 frame" : "1:1 frame").font(.subheadline.monospaced())
                }
                GeometryReader { proxy in
                    let side = min(166, proxy.size.width / 2)
                    thumbnail(width: wide ? 2 * side : side, height: side)
                        .background(Color.white.opacity(0.08))
                        .overlay(Rectangle().strokeBorder(.white, lineWidth: 2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(height: 190).accessibilityHidden(true)
                Picker("Image treatment", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { Text($0.rawValue) }
                }.pickerStyle(.segmented)
                Toggle("Match the artwork’s ratio", isOn: $wide)
                Divider()
                Text(mode == .fit ? ".scaledToFit()" : ".scaledToFill()")
                Text(".frame(width: …, height: …)")
                Text(mode == .crop ? ".clipped()" : "// No clip")
                    .foregroundStyle(mode == .crop ? Color.mint : .orange)
                Text(result).font(.body).fixedSize(horizontal: false, vertical: true)
            }
            .font(.body.monospaced()).padding(24).frame(maxWidth: 520)
        }
        .background(Color(red: 0.035, green: 0.08, blue: 0.13).ignoresSafeArea())
        .task {
            guard recording else { return }
            for _ in 0..<16 {
                for step in [Mode.fit, .overflow, .crop, .fit] {
                    mode = step
                    wide = false
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                }
                wide = true
                do { try await Task.sleep(for: .seconds(2)) } catch { return }
            }
        }
    }
}
