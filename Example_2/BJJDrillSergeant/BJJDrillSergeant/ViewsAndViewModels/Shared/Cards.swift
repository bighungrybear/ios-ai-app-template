//
//  Cards.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The cards and rows of lists. To make one tappable, use it as the label of a plain button.
// Pictures fill the space the card gives them and take no taps of their own.

import SwiftUI

/// A white card with its picture on the right.
struct WideCard<Picture: View, Details: View>: View {
    private let picture: Picture
    private let details: Details
    
    private let pictureWidth: CGFloat = 148
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) { details }
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Color.appBackground, Color.appBackground)
            .multilineTextAlignment(.leading)
            .padding(.leading, 18)
            .padding(.trailing, 10)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
            .padding(.trailing, pictureWidth)
            .background(.white)
            .overlay(alignment: .trailing) {
                Color.clear
                    .frame(width: pictureWidth)
                    .overlay { picture }
                    .clipShape(.rect(cornerRadius: Layout.cardRadius))
                    .allowsHitTesting(false)
            }
            .clipShape(.rect(cornerRadius: Layout.cardRadius))
            .contentShape(.rect(cornerRadius: Layout.cardRadius))
    }
    
    init(@ViewBuilder picture: () -> Picture, @ViewBuilder details: () -> Details) {
        self.picture = picture()
        self.details = details()
    }
}

/// A dark card with a white outline and its picture on top. It takes the width it is given.
///
/// For cards of the same height in an `HStack`, add `.fixedSize(horizontal: false, vertical: true)` to the stack.
struct SmallCard<Picture: View, Details: View>: View {
    private let badge: CardBadge?
    private let picture: Picture
    private let details: Details
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .aspectRatio(1.7, contentMode: .fit)
                .overlay { picture }
                .clipped()
                .overlay(alignment: .bottomTrailing) {
                    badge?
                        .padding(.trailing, 8)
                        .alignmentGuide(.bottom) { $0[VerticalAlignment.center] }
                }
                .allowsHitTesting(false)
            VStack(alignment: .leading, spacing: 6) { details }
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(.white, Color.appPurple)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 10)
                .padding(.top, badge == nil ? 8 : 14)
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.appBackground)
        .clipShape(.rect(cornerRadius: Layout.cardRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(.white, lineWidth: 1)
        }
        .contentShape(.rect(cornerRadius: Layout.cardRadius))
    }
    
    init(badge: CardBadge? = nil, @ViewBuilder picture: () -> Picture, @ViewBuilder details: () -> Details) {
        self.badge = badge
        self.picture = picture()
        self.details = details()
    }
}

/// The round mark on the lower edge of a small card's picture: lime when on, purple when off.
struct CardBadge: View {
    let systemImage: String
    let isOn: Bool
    
    var body: some View {
        Image(systemName: systemImage)
            .font(.caption.bold())
            .foregroundStyle(isOn ? Color.appBackground : .white)
            .padding(5)
            .frame(minWidth: 24, minHeight: 24)
            .background(isOn ? Color.appLime : Color.appPurple, in: .circle)
            .accessibilityHidden(true)
    }
}

/// A white row with round ends. With large text, the trailing part moves below the content.
struct PillRow<Leading: View, Content: View, Trailing: View>: View {
    private let leading: Leading
    private let content: Content
    private let trailing: Trailing
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        let isLarge = dynamicTypeSize > .xLarge
        let texts = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 8))
        HStack(spacing: 12) {
            leading
            texts {
                VStack(alignment: .leading, spacing: 2) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: isLarge ? .leading : .trailing, spacing: 2) { trailing }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.appBackground, Color.appPurple)
        .multilineTextAlignment(.leading)
        .padding(.leading, 10)
        .padding(.trailing, 20)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, minHeight: 2 * Layout.pillRadius)
        .background(.white, in: .rect(cornerRadius: Layout.pillRadius))
        .contentShape(.rect(cornerRadius: Layout.pillRadius))
    }
    
    init(
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.leading = leading()
        self.content = content()
        self.trailing = trailing()
    }
}

#Preview("Cards") {
    VStack(spacing: Layout.cardSpacing) {
        WideCard {
            CoverPicture("mat-basics")
        } details: {
            Text("Mat Basics").font(.headline)
            Text("The movements every escape is built on.").font(.caption)
            WrappingRow {
                StatLabel("15 min", systemImage: "clock.fill")
                StatLabel("95 kcal", systemImage: "flame.fill")
            }
        }
        SmallCard(badge: CardBadge(systemImage: "checkmark", isOn: true)) {
            CoverPicture("fight-pace")
        } details: {
            Text("Fight Pace").font(.footnote).foregroundStyle(Color.appLime)
            StatLabel("20 min", systemImage: "clock.fill")
        }
        .frame(width: 156)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(.horizontal, Layout.sideMargin)
    .screenBackground()
}

#Preview("Pill row") {
    PillRow {
        Image(systemName: "figure.martial.arts")
            .foregroundStyle(.white)
            .frame(width: 46, height: 46)
            .background(Color.appPurple, in: .circle)
    } content: {
        Text("Bridge (Upa)").font(.subheadline)
        StatLabel("5 min", systemImage: "clock.fill")
    } trailing: {
        Text("10 reps per side").font(.footnote).foregroundStyle(Color.appPurple)
    }
    .padding(.horizontal, Layout.sideMargin)
    .screenBackground()
}
