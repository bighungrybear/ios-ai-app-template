//
//  StatLabel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// A small icon and text, such as a clock and "15 min".
///
/// The text takes the first foreground style and the icon the second. The cards set both.
/// Elsewhere write, for example, `.foregroundStyle(.white, Color.appPurple)`.
struct StatLabel: View {
    private let text: String
    private let systemImage: String
    
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: systemImage)
                .imageScale(.small)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
    }
    
    init(_ text: String, systemImage: String) {
        self.text = text
        self.systemImage = systemImage
    }
}

/// Puts views next to each other and starts a new line when one does not fit.
/// Use it for a card's stats: `WrappingRow { StatLabel(...); StatLabel(...) }`.
nonisolated struct WrappingRow: SwiftUI.Layout {
    var spacing: CGFloat = 12
    var lineSpacing: CGFloat = 4
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        Self.arrange(sizes(of: subviews, width: proposal.width), width: proposal.width ?? .infinity,
                     spacing: spacing, lineSpacing: lineSpacing).size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = sizes(of: subviews, width: bounds.width)
        let origins = Self.arrange(sizes, width: bounds.width, spacing: spacing, lineSpacing: lineSpacing).origins
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: CGPoint(x: bounds.minX + origins[index].x, y: bounds.minY + origins[index].y),
                proposal: ProposedViewSize(sizes[index])
            )
        }
    }
    
    /// Each view's own size, or wrapped if it is wider than a whole line.
    private func sizes(of subviews: Subviews, width: CGFloat?) -> [CGSize] {
        subviews.map { subview in
            let ideal = subview.sizeThatFits(.unspecified)
            guard let width, ideal.width > width else { return ideal }
            return subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
        }
    }
    
    static func arrange(
        _ sizes: [CGSize], width: CGFloat, spacing: CGFloat, lineSpacing: CGFloat
    ) -> (origins: [CGPoint], size: CGSize) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, widest: CGFloat = 0
        for size in sizes {
            if x > 0, x + size.width > width {
                x = 0
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            widest = max(widest, x + size.width)
            lineHeight = max(lineHeight, size.height)
            x += size.width + spacing
        }
        return (origins, CGSize(width: widest, height: y + lineHeight))
    }
}

#Preview {
    WrappingRow {
        StatLabel("15 min", systemImage: "clock.fill")
        StatLabel("95 kcal", systemImage: "flame.fill")
        StatLabel("3 exercises", systemImage: "figure.martial.arts")
    }
    .foregroundStyle(.white, Color.appPurple)
    .frame(width: 150)
    .screenBackground()
}
