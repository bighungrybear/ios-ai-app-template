//
//  VideoOpenerService.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import UIKit

protocol VideoOpenerProtocol {
    func open(_ url: URL)
}

/// Opens a video in the YouTube app, or in the browser if it is not installed.
final class VideoOpenerService: VideoOpenerProtocol {
    
    func open(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
