//
//  CookingTimerView.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Shows a step's countdown with its Start, Pause and Reset buttons.
struct CookingTimerView: View {
    let timer: CookingTimer
    
    /// Read in `body` so the view is redrawn at once when the app returns from the background
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        let _ = scenePhase
        // Only redraws the view: the time always comes from the timer
        TimelineView(.periodic(from: redrawStart, by: 1)) { _ in
            VStack(spacing: 12) {
                time
                buttons
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 16))
    }
    
    /// Redraws happen a whole number of seconds from this date. It is a whole number of seconds
    /// before the end, so each redraw is when the number changes
    private var redrawStart: Date {
        timer.endDate?.addingTimeInterval(-timer.duration) ?? .now
    }
    
    private var time: some View {
        let remaining = Duration.seconds(timer.remaining.rounded(.up))
        
        return VStack(spacing: 4) {
            Text(remaining, format: timeFormat)
                .font(.largeTitle.bold())
                .monospacedDigit()
                .accessibilityLabel("Timer")
                .accessibilityValue(Text(remaining, format: .units(width: .wide)))
                .accessibilityAddTraits(.updatesFrequently)
                .accessibilityIdentifier("timer-remaining-label")
            
            if timer.phase == .finished {
                Text("Time's up")
                    .font(.headline)
                    .foregroundStyle(.green)
                    .accessibilityIdentifier("timer-finished-label")
            }
        }
    }
    
    /// Hours only for the timers that need them
    private var timeFormat: Duration.TimeFormatStyle {
        .time(pattern: timer.duration >= 3600 ? .hourMinuteSecond : .minuteSecond)
    }
    
    private var buttons: some View {
        HStack(spacing: 12) {
            switch timer.phase {
            case .ready:
                Button("Start", action: timer.start)
                    .accessibilityIdentifier("timer-start-button")
            case .running:
                Button("Pause", action: timer.pause)
                    .accessibilityIdentifier("timer-pause-button")
            case .paused:
                Button("Continue", action: timer.start)
                    .accessibilityIdentifier("timer-start-button")
            case .finished:
                EmptyView()
            }
            
            Button("Reset", action: timer.reset)
                .disabled(timer.phase == .ready)
                .accessibilityIdentifier("timer-reset-button")
        }
        .buttonStyle(.bordered)
    }
}

#Preview {
    CookingTimerView(timer: CookingTimer(seconds: 5))
        .padding()
}
