//
//  PixelCell.swift
//  Occcam News
//
//  Created by Brian Munjoma on 06/02/2026.
//

import SwiftUI

struct PixelCell {
    // MARK: Environment

    // MARK: Private Properties
    let isOn: Bool
    let size: CGFloat
    let color: Color
    var brightness: Int = 1
    var shadowBrightness: Int = 1

    // MARK: Public Properties

    // MARK: @State

    // MARK: Stored Properties

    // MARK: Computed Properties

    // MARK: init
}

// MARK: - View
extension PixelCell: View {
    // MARK: Body
    var body: some View {
        ZStack {
            ForEach(0..<brightness, id: \.self) { _ in
                Rectangle()
            }
        }
        .foregroundStyle(isOn ? color : .clear)
        .frame(width: size, height: size)
        .modifier(
            ShadowStack(enabled: isOn, color: color, count: shadowBrightness)
        )
    }
    // MARK: Viewbuilders
}

struct ShadowStack: ViewModifier {
    let enabled: Bool
    let color: Color
    let count: Int

    func body(content: Content) -> some View {
        content
            .overlay(
                ForEach(0..<count, id: \.self) { _ in
                    content
                        .shadow(
                            color: enabled ? color : .clear,
                            radius: 10
                        )
                }
            )
    }
}

#Preview {
    PixelCell(isOn: false, size: 25.0, color: .red, brightness: 1, shadowBrightness: 1)
}

import Combine
struct Pixel: View {

    var brightness: Int = 1
    var shadowBrightness: Int = 1
    var color: Color
    var rotation: Angle = .degrees(.zero)
    var tileSize: CGFloat = 64
    var pixelSize: CGFloat = 10
    var spacing = CGFloat.zero
    var timerInterval = 0.1
    var animationDuration = 0.25
    var pattern: [[Int]] = [[1, 2, 3, 6, 9, 8, 7, 4]]
    @State private var step = Int.zero

    private var timer: Publishers.Autoconnect<Timer.TimerPublisher> {
        Timer
            .publish(every: timerInterval, on: .main, in: .common)
            .autoconnect()
    }

    private var frames: [[Int]] {
        guard let first = pattern.first else { return [] }
        if pattern.count == 1 { return first.map { [$0] } }

        let allSingles = pattern.allSatisfy { $0.count == 1 }
        if allSingles {
            let merged = pattern.compactMap { $0.first }
            return [merged, []]
        }

        return pattern
    }

    var body: some View {
        let offSet = Set(frames.isEmpty ? [] : frames[step % frames.count])

        return VStack(spacing: spacing) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<3, id: \.self) { column in
                        let index = (row * 3) + column + 1
                        let isOn = offSet.contains(index)
                        PixelCell(
                            isOn: isOn,
                            size: pixelSize,
                            color: color,
                            brightness: brightness,
                            shadowBrightness: shadowBrightness
                        )
                            .rotationEffect(rotation)
                    }
                }
            }
        }
        .frame(width: tileSize, height: tileSize)
        .onReceive(timer) { _ in
            guard !frames.isEmpty else { return }
            withAnimation(.smooth(duration: animationDuration)) {
                step = (step + 1) % frames.count
            }
        }
        .onChange(of: frames.count) { _, _ in
            if step >= frames.count { step = 0 }
        }
    }
}

#Preview {
    Group {
        Pixel(brightness: 3, color: .red)
        Pixel(brightness: 3, color: .red, pattern: [[1, 2, 3, 4, 5, 6]])
        Pixel(brightness: 3, color: .red, pattern: [[2], [4], [6], [8]])
        Pixel(brightness: 3, color: .red, pattern: [[2, 6, 8, 4]])
        Pixel(brightness: 3, color: .red, pattern: [[1, 2], [5], [7, 8, 9]])
    }
}
