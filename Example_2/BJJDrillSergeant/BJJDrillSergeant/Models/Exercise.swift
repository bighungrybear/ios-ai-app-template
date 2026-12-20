//
//  Exercise.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import CoreGraphics
import Foundation

/// The shape of an exercise's video, which decides how its picture is cropped.
nonisolated enum VideoShape {
    case tall
    case wide
}

nonisolated struct Exercise: Identifiable, Hashable {
    let id: Int
    let name: String
    let amount: String
    /// An estimate for all three rounds with rest.
    let minutes: Int
    /// Used only to estimate calories, never shown.
    let intensity: Int
    let summary: String
    let videoID: String
    let channel: String
    let shape: VideoShape
    /// Width of the black bar on the left and right of a wide picture.
    let sideBar: CGFloat
    
    var videoURL: URL {
        URL(string: "https://www.youtube.com/watch?v=\(videoID)")!
    }
    
    var pictureURL: URL {
        URL(string: "https://i.ytimg.com/vi/\(videoID)/hqdefault.jpg")!
    }
    
    /// The part of the 480 x 360 picture without blurred sides or black bars, slightly
    /// smaller than the video so that no dark edge shows.
    var pictureCrop: CGRect {
        switch shape {
        case .tall:
            CGRect(x: 140, y: 0, width: 200, height: 360)
        case .wide:
            CGRect(x: sideBar, y: 46, width: 480 - 2 * sideBar, height: 267)
        }
    }
}
