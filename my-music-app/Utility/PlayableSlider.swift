//
//  PlayableSlider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/6/24.
//  Updated to modern UI patterns: smoother updates, accessibility, and customization.
//

#if os(iOS)

import SwiftUI
import AVKit
import UIKit

/// PlayableSlider is a thin layer over UISlider to show playback progress.
/// - Smooth, frame-synced updates via CADisplayLink (pauses when not playing)
/// - Distinguishes user-driven vs timer-driven changes via two bindings
/// - Accessible with adjustable actions and VoiceOver hints
public struct PlayableSlider: UIViewRepresentable {

    // MARK: - Inputs
    var getSliderValue: () -> Float
    @Binding var sliderValueUser: Float
    @Binding var sliderValueTimer: Float
    @Binding var isPlaying: Bool

    // MARK: - Appearance customization
    var minimumValue: Float = 0
    var maximumValue: Float = 1
    var minimumTrackTintColor: UIColor? = .systemBlue
    var maximumTrackTintColor: UIColor? = .systemGray4
    var thumbTintColor: UIColor? = .white

    public init(
        getSliderValue: @escaping () -> Float,
        sliderValueUser: Binding<Float>,
        sliderValueTimer: Binding<Float>,
        isPlaying: Binding<Bool>,
        minimumTrackTintColor: UIColor? = .systemBlue,
        maximumTrackTintColor: UIColor? = .systemGray4,
        thumbTintColor: UIColor? = .white
    ) {
        self.getSliderValue = getSliderValue
        self._sliderValueUser = sliderValueUser
        self._sliderValueTimer = sliderValueTimer
        self._isPlaying = isPlaying
        self.minimumTrackTintColor = minimumTrackTintColor
        self.maximumTrackTintColor = maximumTrackTintColor
        self.thumbTintColor = thumbTintColor
    }

    private final class AccessibleSlider: UISlider {
        weak var coordinator: PlayableSlider.Coordinator?

        override func accessibilityIncrement() {
            super.accessibilityIncrement()
        }

        override func accessibilityDecrement() {
            super.accessibilityDecrement()
        }
    }

    public func makeUIView(context: Context) -> UISlider {
        let slider = AccessibleSlider(frame: .zero)
        slider.minimumValue = minimumValue
        slider.maximumValue = maximumValue
        slider.minimumTrackTintColor = minimumTrackTintColor
        slider.maximumTrackTintColor = maximumTrackTintColor
        slider.thumbTintColor = thumbTintColor

        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.valueChanged(_:)),
            for: .valueChanged
        )
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.touchDown(_:)),
            for: .touchDown
        )
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.touchUp(_:)),
            for: [.touchUpInside, .touchUpOutside, .touchCancel]
        )

        // Accessibility
        slider.isAccessibilityElement = true
        slider.accessibilityTraits = [.adjustable]
        slider.accessibilityLabel = "Playback position"
        slider.accessibilityHint = "Adjusts the current playback position"
        slider.coordinator = context.coordinator

        context.coordinator.attach(slider: slider)
        context.coordinator.configureDisplayLink()
        return slider
    }

    public func updateUIView(_ uiView: UISlider, context: Context) {
        // Update appearance if values changed externally
        uiView.minimumValue = minimumValue
        uiView.maximumValue = maximumValue
        uiView.minimumTrackTintColor = minimumTrackTintColor
        uiView.maximumTrackTintColor = maximumTrackTintColor
        uiView.thumbTintColor = thumbTintColor

        // Drive display link state
        context.coordinator.setPlaying(isPlaying)
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // MARK: - Coordinator
    public final class Coordinator: NSObject {
        private var parent: PlayableSlider
        private weak var sliderRef: UISlider?
        private var displayLink: CADisplayLink?
        private var isScrubbing: Bool = false
        private let feedback = UISelectionFeedbackGenerator()

        init(_ parent: PlayableSlider) {
            self.parent = parent
            super.init()
        }

        func attach(slider: UISlider) {
            self.sliderRef = slider
        }

        // MARK: Display Link
        func configureDisplayLink() {
            let link = CADisplayLink(target: self, selector: #selector(tick))
            // Prefer the default runloop mode so it pauses during heavy interactions
            link.add(to: .main, forMode: .common)
            link.isPaused = true
            displayLink = link
        }

        func setPlaying(_ playing: Bool) {
            displayLink?.isPaused = !playing || isScrubbing
        }

        @MainActor
        @objc private func tick() {
            guard !isScrubbing else { return }
            let newValue = parent.getSliderValue()
            // Clamp to bounds
            let clamped = min(max(newValue, parent.minimumValue), parent.maximumValue)
            sliderRef?.setValue(clamped, animated: true)
            parent.sliderValueTimer = clamped
        }

        // MARK: - User Interaction
        @MainActor
        @objc func valueChanged(_ sender: UISlider) {
            let value = sender.value
            parent.sliderValueUser = value
            // Light haptic on coarse steps to avoid over-triggering
            if Int(value * 100) % 5 == 0 { feedback.selectionChanged() }
        }

        @objc func touchDown(_ sender: UISlider) {
            isScrubbing = true
            feedback.prepare()
            setPlaying(false)
        }

        @objc func touchUp(_ sender: UISlider) {
            isScrubbing = false
            setPlaying(true)
        }

        deinit {
            displayLink?.invalidate()
        }
    }
}

#if DEBUG
import SwiftUI
struct PlayableSliderPreview: PreviewProvider {
    static var previews: some View {
        StatefulPreview()
            .padding()
            .previewLayout(.sizeThatFits)
    }

    struct StatefulPreview: View {
        @State var user: Float = 0
        @State var timer: Float = 0
        @State var playing: Bool = true
        @State var current: Float = 0
        let duration: Float = 240

        var body: some View {
            VStack(spacing: 16) {
                PlayableSlider (
                    getSliderValue: { current },
                    sliderValueUser: $user,
                    sliderValueTimer: $timer,
                    isPlaying: $playing
                )
                .onChange(of: user) { _, new in
                    current = new
                }
                Text("User: \(Int(user))  Timer: \(Int(timer))")
            }
        }
    }
}
#endif
#endif

