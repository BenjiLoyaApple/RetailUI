import SwiftUI

/// Confetti that bursts from the center each time `trigger` grows.
///
/// ```swift
/// OrderPlacedView()
///     .overlay { ParticleBurst(trigger: ordersPlaced) }
/// ```
public struct ParticleBurst: View {
    private static let duration: TimeInterval = 2.6

    private let colors: [Color]
    private let count: Int
    private let trigger: Int

    @State private var burst: Burst?

    /// Creates a burst. Nothing is drawn until `trigger` is above zero.
    ///
    /// - Parameters:
    ///   - colors: The particles' colors.
    ///   - count: The number of particles.
    ///   - trigger: Increase it to start a new burst.
    public init(colors: [Color] = [.orange, .yellow, .indigo, .pink], count: Int = 70, trigger: Int) {
        self.colors = colors
        self.count = count
        self.trigger = trigger
    }

    public var body: some View {
        Color.clear
            .overlay {
                if let burst {
                    TimelineView(.animation) { timeline in
                        Canvas { context, size in
                            let elapsed = timeline.date.timeIntervalSince(burst.startedAt)
                            for particle in burst.particles {
                                draw(particle, elapsed: elapsed, in: size, context: context)
                            }
                        }
                    }
                }
            }
            .allowsHitTesting(false)
            .task(id: trigger) {
                guard trigger > 0, !colors.isEmpty else { return }
                burst = Burst(particles: (0..<count).map { _ in Particle(color: colors.randomElement() ?? .primary) })
                try? await Task.sleep(for: .seconds(Self.duration))
                guard !Task.isCancelled else { return }
                burst = nil
            }
    }

    private func draw(_ particle: Particle, elapsed: TimeInterval, in size: CGSize, context: GraphicsContext) {
        let gravity = 620.0
        let drag = 1.7
        let glide = (1 - exp(-drag * elapsed)) / drag
        let progress = min(max(elapsed / Self.duration, 0), 1)

        var copy = context
        copy.opacity = min(1, (1 - progress) * 2.5)
        copy.translateBy(
            x: size.width / 2 + cos(particle.angle) * particle.speed * glide,
            y: size.height / 2 + sin(particle.angle) * particle.speed * glide + gravity * (elapsed - glide) / drag
        )
        copy.rotate(by: .radians(particle.spin * elapsed))
        copy.scaleBy(x: 1, y: particle.isStrip ? cos(particle.flutter * elapsed) : 1)

        let side = particle.side
        let rect = particle.isStrip
            ? CGRect(x: -side / 2, y: -side, width: side, height: side * 2)
            : CGRect(x: -side / 2, y: -side / 2, width: side, height: side)
        let path = particle.isStrip ? Path(roundedRect: rect, cornerRadius: 1.5) : Path(ellipseIn: rect)
        copy.fill(path, with: .color(particle.color))
    }
}

private struct Burst {
    let startedAt = Date.now
    let particles: [Particle]
}

private struct Particle {
    let color: Color
    let angle = -Double.pi / 2 + .random(in: -0.95...0.95)
    let speed = Double.random(in: 320...1050)
    let spin = Double.random(in: -6...6)
    let flutter = Double.random(in: 5...12)
    let side = CGFloat.random(in: 4...8)
    let isStrip = Bool.random()
}

#Preview {
    @Previewable @State var trigger = 0

    ParticleBurst(trigger: trigger)
        .overlay {
            Button("Burst") { trigger += 1 }
        }
}
