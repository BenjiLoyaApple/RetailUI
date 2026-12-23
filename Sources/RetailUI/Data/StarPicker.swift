import SwiftUI

/// Large stars that set a rating with a tap or a slide.
///
/// A tap sends a wave of hops through the chosen stars. While a finger slides over the row, the stars rise under it.
/// The highest rating throws sparks. Set `isSent` to gather the stars into one big star with a check mark.
///
/// ```swift
/// StarPicker(rating: $rating, isSent: isSaved)
/// ```
public struct StarPicker: View {
    private let maxRating: Int
    private let size: CGFloat
    private let tint: Color
    private let isSent: Bool
    @Binding private var rating: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hops: [Int]
    @State private var wave = Wave()
    @State private var filledLimit: Int
    @State private var fingerX: CGFloat?
    @State private var sparks = 0
    @State private var ticks = 0

    /// Creates a picker.
    ///
    /// - Parameters:
    ///   - rating: The chosen rating, from one; zero while nothing is chosen.
    ///   - maxRating: The number of stars.
    ///   - size: The stars' font size.
    ///   - tint: The filled stars' color.
    ///   - isSent: Gathers the stars into one big star with a check mark and ignores touches.
    public init(
        rating: Binding<Int>,
        maxRating: Int = 5,
        size: CGFloat = 32,
        tint: Color = .orange,
        isSent: Bool = false
    ) {
        self._rating = rating
        self.maxRating = maxRating
        self.size = size
        self.tint = tint
        self.isSent = isSent
        _hops = State(initialValue: Array(repeating: 0, count: maxRating))
        _filledLimit = State(initialValue: maxRating)
    }

    private var cell: CGFloat { size * 1.44 }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<maxRating, id: \.self) { index in
                Button {
                    choose(index + 1)
                } label: {
                    star(at: index)
                        .frame(width: cell, height: cell)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .highPriorityGesture(slide)
        .allowsHitTesting(!isSent)
        .overlay {
            StarSparks(origins: isSent ? 1 : maxRating, spacing: cell, tint: tint, trigger: sparks)
                .padding(-cell * 3)
        }
        .overlay {
            if isSent {
                SentStar(size: size * 3.4, tint: tint)
                    .fixedSize()
                    .transition(.identity)
            }
        }
        .task(id: wave) { await runWave() }
        .onChange(of: isSent) { _, isSent in
            guard isSent else { return }
            wave = Wave(id: wave.id + 1)
            filledLimit = maxRating
            if !reduceMotion {
                sparks += 1
            }
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.7), trigger: ticks)
    }

    private func star(at index: Int) -> some View {
        let isFilled = index < min(rating, filledLimit)
        let lift = lift(at: index)
        let middle = CGFloat(maxRating - 1) / 2

        return ZStack {
            Image(systemName: "star.fill")
                .foregroundStyle(Color.primary.opacity(0.15))
            Image(systemName: "star.fill")
                .foregroundStyle(tint)
                .opacity(isFilled ? 1 : 0)
                .scaleEffect(isFilled || reduceMotion ? 1 : 0.4)
        }
        .font(.system(size: size))
        .animation(.spring(duration: 0.3, bounce: 0.35), value: isFilled)
        .modifier(StarHop(trigger: hops[index], height: size * 0.5))
        .scaleEffect(1 + 0.55 * lift, anchor: .bottom)
        .offset(y: -size * 0.45 * lift)
        .animation(fingerX == nil ? .spring(duration: 0.55, bounce: 0.5) : .interactiveSpring(duration: 0.18), value: fingerX)
        .scaleEffect(isSent ? 0.35 : 1)
        .rotationEffect(.degrees(isSent && !reduceMotion ? 180 : 0))
        .offset(x: isSent && !reduceMotion ? (middle - CGFloat(index)) * cell : 0)
        .opacity(isSent ? 0 : 1)
        .animation(.smooth(duration: 0.4).delay(reduceMotion ? 0 : Double(index) * 0.035), value: isSent)
    }

    private func lift(at index: Int) -> CGFloat {
        guard let fingerX, !reduceMotion else { return 0 }
        let distance = (fingerX - (CGFloat(index) + 0.5) * cell) / cell
        return exp(-distance * distance * 0.9)
    }

    private var slide: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                fingerX = min(max(value.location.x, 0), cell * CGFloat(maxRating))
                let next = min(max(Int((value.location.x / cell).rounded(.up)), 1), maxRating)
                filledLimit = maxRating
                guard next != rating else { return }
                rating = next
                ticks += 1
                if next == maxRating, !reduceMotion {
                    sparks += 1
                }
            }
            .onEnded { _ in fingerX = nil }
    }

    private func choose(_ next: Int) {
        filledLimit = reduceMotion ? maxRating : min(rating, next)
        rating = next
        wave = Wave(id: wave.id + 1, rating: next)
    }

    private func runWave() async {
        guard wave.rating > 0 else { return }
        guard !reduceMotion else {
            ticks += 1
            return
        }
        for index in 0..<wave.rating {
            hops[index] += 1
            filledLimit = max(filledLimit, index + 1)
            ticks += 1
            try? await Task.sleep(for: .milliseconds(60))
            guard !Task.isCancelled else { return }
        }
        filledLimit = maxRating
        guard wave.rating == maxRating else { return }
        try? await Task.sleep(for: .milliseconds(160))
        guard !Task.isCancelled else { return }
        sparks += 1
    }
}

private struct Wave: Equatable {
    var id = 0
    var rating = 0
}

private struct StarHop: ViewModifier {
    let trigger: Int
    let height: CGFloat

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: Hop(), trigger: trigger) { view, hop in
            view
                .scaleEffect(hop.scale)
                .rotationEffect(.degrees(hop.angle), anchor: UnitPoint(x: 0.5, y: 0.54))
                .offset(y: hop.offset)
        } keyframes: { @Sendable [height] _ in
            KeyframeTrack(\.offset) {
                CubicKeyframe(-height, duration: 0.2)
                SpringKeyframe(0, duration: 0.4, spring: .bouncy)
            }
            KeyframeTrack(\.scale) {
                CubicKeyframe(0.7, duration: 0.06)
                CubicKeyframe(1.28, duration: 0.18)
                SpringKeyframe(1, duration: 0.36, spring: .bouncy)
            }
            KeyframeTrack(\.angle) {
                MoveKeyframe(-72)
                CubicKeyframe(10, duration: 0.26)
                SpringKeyframe(0, duration: 0.34, spring: .bouncy)
            }
        }
    }
}

private struct Hop {
    var offset: CGFloat = 0
    var scale: CGFloat = 1
    var angle: Double = 0
}

private struct SentStar: View {
    let size: CGFloat
    let tint: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    @State private var isChecked = false

    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size))
            .foregroundStyle(tint)
            .overlay {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.27, weight: .bold))
                    .foregroundStyle(.white)
                    .scaleEffect(isChecked || reduceMotion ? 1 : 0.3)
                    .opacity(isChecked ? 1 : 0)
                    .offset(y: size * 0.04)
            }
            .scaleEffect(isShown || reduceMotion ? 1 : 0.2)
            .rotationEffect(.degrees(isShown || reduceMotion ? 0 : -144))
            .opacity(isShown ? 1 : 0)
            .task {
                withAnimation(.spring(duration: 0.55, bounce: 0.4).delay(0.3)) { isShown = true }
                withAnimation(.spring(duration: 0.4, bounce: 0.5).delay(0.6)) { isChecked = true }
            }
    }
}

private struct StarSparks: View {
    private static let duration: TimeInterval = 1.1

    let origins: Int
    let spacing: CGFloat
    let tint: Color
    let trigger: Int

    @State private var burst: Burst?

    var body: some View {
        Color.clear
            .overlay {
                if let burst {
                    TimelineView(.animation) { timeline in
                        Canvas { context, size in
                            guard let star = context.resolveSymbol(id: 0) else { return }
                            let elapsed = timeline.date.timeIntervalSince(burst.startedAt)
                            for spark in burst.sparks {
                                draw(spark, star: star, elapsed: elapsed, in: size, context: context)
                            }
                        } symbols: {
                            Image(systemName: "star.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(tint)
                                .tag(0)
                        }
                    }
                }
            }
            .allowsHitTesting(false)
            .task(id: trigger) {
                guard trigger > 0 else { return }
                let count = origins == 1 ? 18 : origins * 4
                burst = Burst(sparks: (0..<count).map { index in
                    Spark(x: (CGFloat(index % origins) - CGFloat(origins - 1) / 2) * spacing)
                })
                try? await Task.sleep(for: .seconds(Self.duration))
                guard !Task.isCancelled else { return }
                burst = nil
            }
    }

    private func draw(_ spark: Spark, star: GraphicsContext.ResolvedSymbol, elapsed: TimeInterval, in size: CGSize, context: GraphicsContext) {
        let progress = min(max(elapsed / Self.duration, 0), 1)
        let glide = 1 - pow(1 - progress, 3)
        var copy = context
        copy.opacity = min(1, (1 - progress) * 2.5)
        copy.translateBy(
            x: size.width / 2 + spark.x + cos(spark.angle) * spark.distance * glide,
            y: size.height / 2 + sin(spark.angle) * spark.distance * glide + 46 * progress * progress
        )
        copy.rotate(by: .radians(spark.spin * progress))
        let scale = spark.scale * (1 - 0.7 * progress)
        copy.scaleBy(x: scale, y: scale)
        copy.draw(star, at: .zero)
    }
}

private struct Burst {
    let startedAt = Date.now
    let sparks: [Spark]
}

private struct Spark {
    let x: CGFloat
    let angle = Double.random(in: -Double.pi...Double.pi)
    let distance = Double.random(in: 40...105)
    let spin = Double.random(in: -5...5)
    let scale = Double.random(in: 0.45...1)
}

#Preview {
    @Previewable @State var rating = 0
    @Previewable @State var isSent = false

    VStack(spacing: 60) {
        StarPicker(rating: $rating, size: 38, isSent: isSent)
        Button(isSent ? "Reset" : "Send") { isSent.toggle() }
    }
    .padding(80)
}
