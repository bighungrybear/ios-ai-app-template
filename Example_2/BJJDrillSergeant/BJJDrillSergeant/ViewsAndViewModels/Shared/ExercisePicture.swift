//
//  ExercisePicture.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Pictures that fill the space they are given and never change the layout around them.
// VoiceOver skips them: label the control they are in.

import SwiftUI

/// A video's picture from the internet, without its blurred sides or black bars.
struct ExercisePicture: View {
    private let url: URL
    private let crop: CGRect
    
    /// Changing this starts a new load.
    @State private var attempt = 0
    @State private var hasFailed = false
    
    var body: some View {
        Color.clear
            .overlay {
                GeometryReader { geometry in
                    AsyncImage(url: url) { phase in
                        content(for: phase, size: geometry.size)
                    }
                    .id(attempt)
                }
                .allowsHitTesting(false)
            }
            .clipped()
            .contentShape(.rect)
            .accessibilityHidden(true)
            .onAppear {
                if hasFailed {
                    hasFailed = false
                    attempt += 1
                }
            }
    }
    
    @ViewBuilder
    private func content(for phase: AsyncImagePhase, size: CGSize) -> some View {
        switch phase {
        case .success(let image):
            let frame = PictureCrop.pictureFrame(showing: crop, in: size)
            image
                .resizable()
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
        case .failure(let error):
            placeholder(size: size)
                .onAppear {
                    if (error as? URLError)?.code == .cancelled {
                        // Scrolling stops a load, and AsyncImage does not start it again
                        attempt += 1
                    } else {
                        hasFailed = true
                    }
                }
        default:
            placeholder(size: size)
        }
    }
    
    private func placeholder(size: CGSize) -> some View {
        Image(systemName: "figure.martial.arts")
            .resizable()
            .scaledToFit()
            .foregroundStyle(Color.appLightPurple)
            .frame(width: size.width * 0.45, height: size.height * 0.45)
            .frame(width: size.width, height: size.height)
            .background(.white.opacity(0.1))
            .background(Color.appBackground)
    }
    
    /// `crop` is the part to show, in the 480 × 360 picture.
    init(url: URL, crop: CGRect) {
        self.url = url
        self.crop = crop
    }
}

/// Where to put a 480 × 360 picture so that its cropped part fills a space.
nonisolated enum PictureCrop {
    static let pictureSize = CGSize(width: 480, height: 360)
    
    /// The whole picture's frame, in the coordinates of the space.
    static func pictureFrame(showing crop: CGRect, in space: CGSize) -> CGRect {
        let scale = max(space.width / crop.width, space.height / crop.height)
        return CGRect(
            x: space.width / 2 - crop.midX * scale,
            y: space.height / 2 - crop.midY * scale,
            width: pictureSize.width * scale,
            height: pictureSize.height * scale
        )
    }
}

/// A picture from the app's assets: a workout's cover or the Home banner.
struct CoverPicture: View {
    private let name: String
    
    var body: some View {
        Color.clear
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .allowsHitTesting(false)
            }
            .clipped()
            .contentShape(.rect)
            .accessibilityHidden(true)
    }
    
    init(_ name: String) {
        self.name = name
    }
}

#Preview {
    VStack {
        ExercisePicture(
            url: URL(string: "https://i.ytimg.com/vi/d7ZQzwka_6I/hqdefault.jpg")!,
            crop: CGRect(x: 140, y: 0, width: 200, height: 360)
        )
        .frame(width: 210, height: 300)
        ExercisePicture(
            url: URL(string: "https://example.com/missing.jpg")!,
            crop: CGRect(x: 140, y: 0, width: 200, height: 360)
        )
        .frame(width: 147, height: 110)
        CoverPicture("fight-pace")
            .frame(width: 147, height: 110)
    }
    .screenBackground()
}
