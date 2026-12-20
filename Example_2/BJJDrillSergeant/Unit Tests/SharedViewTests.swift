//
//  SharedViewTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import CoreGraphics
import Testing
@testable import BJJDrillSergeant

struct SharedViewTests {
    
    private static let tall = CGRect(x: 140, y: 0, width: 200, height: 360)
    private static let wide = CGRect(x: 0, y: 46, width: 480, height: 268)
    private static let square = CGRect(x: 60, y: 46, width: 360, height: 268)
    
    @Test(arguments: [tall, wide, square], [
        CGSize(width: 148, height: 110),
        CGSize(width: 46, height: 46),
        CGSize(width: 320, height: 180),
        CGSize(width: 323, height: 457),
        CGSize(width: 148, height: 400),
    ])
    func aPictureFillsItsSpaceAndShowsNothingOutsideTheCrop(crop: CGRect, space: CGSize) {
        let frame = PictureCrop.pictureFrame(showing: crop, in: space)
        let scale = frame.width / 480
        #expect(abs(frame.height - 360 * scale) < 0.001)
        
        // The part of the picture that the space shows
        let shown = CGRect(
            x: -frame.minX / scale,
            y: -frame.minY / scale,
            width: space.width / scale,
            height: space.height / scale
        )
        #expect(crop.insetBy(dx: -0.001, dy: -0.001).contains(shown))
        #expect(abs(shown.midX - crop.midX) < 0.001)
        #expect(abs(shown.midY - crop.midY) < 0.001)
        // No more is cut off than needed
        #expect(abs(shown.width - crop.width) < 0.001 || abs(shown.height - crop.height) < 0.001)
    }
    
    @Test func aRowStartsANewLineWhenAViewDoesNotFit() {
        let sizes = [CGSize(width: 50, height: 10), CGSize(width: 40, height: 14), CGSize(width: 60, height: 10)]
        let result = WrappingRow.arrange(sizes, width: 100, spacing: 10, lineSpacing: 4)
        #expect(result.origins == [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 0, y: 18)])
        #expect(result.size == CGSize(width: 100, height: 28))
    }
    
    @Test func aViewWiderThanTheLineGetsALineOfItsOwn() {
        let sizes = [CGSize(width: 120, height: 10), CGSize(width: 40, height: 10)]
        let result = WrappingRow.arrange(sizes, width: 100, spacing: 10, lineSpacing: 4)
        #expect(result.origins == [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 14)])
    }
}
