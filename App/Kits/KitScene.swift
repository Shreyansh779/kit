import SwiftUI

/// The kit on Home. A paid part fills up, snaps off the frame and goes onto the kit. Tap it to build it all again.
struct KitScene: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let name: String
    let art: KitArt
    let progress: KitProgress

    /// Where the animation is heading.
    @State private var target: KitProgress
    @State private var reach: Int
    @State private var paid: Double
    @State private var landed: Double
    @State private var grown: Double
    @State private var snaps = 0
    @State private var clicks = 0
    @State private var isRebuilding = false

    init(name: String, art: KitArt, progress: KitProgress) {
        self.name = name
        self.art = art
        self.progress = progress
        _target = State(initialValue: progress)
        _reach = State(initialValue: progress.parts)
        _paid = State(initialValue: progress.paid)
        _landed = State(initialValue: Double(progress.parts))
        _grown = State(initialValue: progress.isDone ? 1 : 0)
    }

    var body: some View {
        KitDrawing(art: art, reach: reach, paid: paid, landed: landed, grown: grown)
            .overlay(alignment: .bottom) {
                Text("\(progress.parts) of 10 parts")
                    .font(.text(14, .bold))
                    .contentTransition(.numericText())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(height: 28)
                    .background(.plastic, in: .rect(cornerRadius: 9))
                    .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(.edge, lineWidth: 2) }
                    .offset(y: 10)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .padding(.bottom, 10)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .contentShape(.rect)
            .onTapGesture { Task { await rebuild() } }
            .onChange(of: progress) { move() }
            .sensoryFeedback(.impact(weight: .light), trigger: clicks)
            .sensoryFeedback(trigger: snaps) { _, _ in target.isDone ? SensoryFeedback.success : .impact(weight: .medium) }
    }

    private var label: String {
        let built = "\(name) kit, \(progress.parts) of 10 parts built."
        return progress.isDone ? built : "\(built) Next is the \(art.kit.parts[progress.parts].name)."
    }

    private func move() {
        let isMore = progress.parts > target.parts
        target = progress
        if reduceMotion {
            (reach, paid, landed, grown) = (target.parts, target.paid, Double(target.parts), target.isDone ? 1 : 0)
            if isMore { snaps += 1 }
            return
        }
        reach = max(reach, target.parts)
        withAnimation(.easeOut(duration: 0.4)) { paid = target.paid } completion: { land(isMore) }
    }

    /// Just for fun: everything goes back on the frame and clicks on again.
    private func rebuild() async {
        guard !isRebuilding, !reduceMotion, target.parts > 0 else { return }
        isRebuilding = true
        withAnimation(.easeIn(duration: 0.35)) { (landed, grown) = (0, 0) }
        try? await Task.sleep(for: .seconds(0.45))
        for part in 1...target.parts {
            withAnimation(.spring(duration: 0.3, bounce: 0.3)) { landed = Double(part) }
            try? await Task.sleep(for: .seconds(0.15))
            clicks += 1
        }
        withAnimation(.spring(duration: 0.6, bounce: 0.2)) { (landed, grown) = (Double(target.parts), target.isDone ? 1 : 0) }
        isRebuilding = false
    }

    private func land(_ isMore: Bool) {
        let flight: Animation = isMore ? .spring(duration: 0.5, bounce: 0.25) : .smooth(duration: 0.4)
        withAnimation(flight) { landed = Double(target.parts) } completion: {
            reach = target.parts
            if isMore { snaps += 1 }
            withAnimation(.spring(duration: 0.6, bounce: 0.2)) { grown = target.isDone ? 1 : 0 }
        }
    }
}

private extension KitProgress {
    /// Parts with fractions, 0 to 10.
    var paid: Double { Double(parts) + nextPart }
}
