//
//  EditProfileScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct EditProfileScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = EditProfileViewModel<ScreenId>

    private enum Field {
        case name
        case weight
    }

    @State private var viewModel: EditProfileViewModel<ScreenId>
    @FocusState private var focusedField: Field?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .fieldLabel()
                TextField("Name", text: $viewModel.name, prompt: Text("Optional").foregroundStyle(Color.gray))
                    .focused($focusedField, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .weight }
                    .textInputAutocapitalization(.words)
                    .whiteField()
                    .accessibilityIdentifier("edit.name")
                    .onChange(of: viewModel.name) { viewModel.limitName() }

                Text(viewModel.weightTitle)
                    .fieldLabel()
                    .padding(.top, 16)
                TextField(
                    viewModel.weightTitle, text: $viewModel.weightText,
                    prompt: Text("Optional").foregroundStyle(Color.gray)
                )
                .focused($focusedField, equals: .weight)
                .keyboardType(.decimalPad)
                .whiteField()
                .accessibilityIdentifier("edit.weight")
                if !viewModel.isWeightValid {
                    Text(viewModel.weightHint)
                        .font(.footnote)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                }

                Button("Save") { viewModel.save() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("edit.save")
                    .frame(maxWidth: .infinity)
                    .padding(.top, 32)
            }
            .padding(.horizontal, Layout.sideMargin)
            .padding(.vertical, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBackground()
        .pushedScreenTitle("Edit profile")
    }

    init(viewModel: EditProfileViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

private extension View {

    /// A purple label above a field
    func fieldLabel() -> some View {
        font(.subheadline.weight(.medium))
            .foregroundStyle(Color.appPurple)
            .padding(.horizontal, 4)
            .accessibilityHidden(true)
    }

    /// A white rounded field with dark text
    func whiteField() -> some View {
        foregroundStyle(Color.appBackground)
            .tint(Color.appPurple)
            .padding(.horizontal, 16)
            .frame(minHeight: Layout.tapSize)
            .background(.white, in: .rect(cornerRadius: 16))
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        EditProfileScreen<AppCoordinator.ScreenId>(
            viewModel: EditProfileViewModel(screenId: .editProfile)
        )
    }
}
