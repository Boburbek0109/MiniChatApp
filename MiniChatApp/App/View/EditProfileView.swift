//
//  EditProfileView.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 6/15/26.
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    
    private enum Field: Hashable {
        case name
        case bio
    }
    
    private enum PhotoSource: Hashable {
        case avatars
        case gallery
    }
    
    @Environment(AuthViewModel.self) private var authVM
    @Environment(ProfileViewModel.self) private var profileVM
    @Environment(\.dismiss) private var dismiss
    
    @State private var isAvatarPickerPresented = false
    @State private var draftAvatarID: String? = nil
    @State private var selectedSource: PhotoSource = .avatars
    @State private var showUploadUnavailableAlert = false
    private let isPhotoUploadEnabled = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @FocusState private var focusedField: Field?
    
    var body: some View {
        @Bindable var profileVM = profileVM
        Form {
            Section("Photo") {
                HStack {
                    Spacer()
                    
                    if let avatarID = profileVM.avatarID {
                        AvatarView(avatarID: avatarID, size: 90)
                    } else if let selectedImageData = profileVM.selectedImageData,
                              let uiImage = UIImage(data: selectedImageData){
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 90)
                            .clipShape(Circle())
                    } else if let photoURL = profileVM.avatarURL,
                              let url = URL(string: photoURL){
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 90, height: 90)
                        .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 90, height: 90)
                            .foregroundStyle(.gray)
                    }
                    Spacer()
                }
                
                Button("Change Photo") {
                    selectedSource = .avatars
                    selectedPhotoItem = nil
                    draftAvatarID = profileVM.avatarID
                    isAvatarPickerPresented = true
                }
            }
            
            Section("Basic info") {
                TextField("Name", text: $profileVM.username)
                    .textInputAutocapitalization(.never)
                    .focused($focusedField, equals: .name)
                    .submitLabel(.done)
                    .onSubmit { focusedField = nil }
            }
            
            Section("Birthday") {
                Toggle("Add birthday", isOn: $profileVM.hasBirthday)
                
                if profileVM.hasBirthday{
                    DatePicker("Birthday", selection: $profileVM.birthDate, displayedComponents: .date)
                }
            }
            
            Section("Bio"){
                TextEditor(text: $profileVM.bio)
                    .frame(minHeight: 100)
                    .focused($focusedField, equals: .bio)
                Text("\(profileVM.bio.count)/300")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .onChange(of: profileVM.bio){
                if profileVM.bio.count > 300 {
                    profileVM.bio = String(profileVM.bio.prefix(300))
                }
            }
            
            if let errorMessage = profileVM.errorMessage{
                Section{
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Edit Profile")
        .toolbar{
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save"){
                    Task{
                        await profileVM.saveProfile()
                    }
                }
                .disabled(profileVM.isLoading || !profileVM.hasProfileChanges)
            }
            ToolbarItemGroup(placement: .keyboard) {
                if focusedField == .bio {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
        }
        .task { await profileVM.loadProfile() }
        //        .onChange(of: selectedPhotoItem) {
        //            Task{
        //                await profileVM.loadSelectedImage(from: selectedPhotoItem)
        //            }
        //        }
        .alert("Profile updated", isPresented: $profileVM.isSaved) {
            Button("OK!") { dismiss() }
        } message: {
            Text("Your profile was updated successfully")
                .foregroundStyle(.green)
        }
        .sheet(isPresented: $isAvatarPickerPresented) {
            NavigationStack {
                VStack {
                    Picker("Photo Source", selection: $selectedSource) {
                        Text("Avatars")
                            .tag(PhotoSource.avatars)
                        Text("Gallery")
                            .tag(PhotoSource.gallery)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: selectedSource) {
                        if selectedSource == .gallery && !isPhotoUploadEnabled {
                            showUploadUnavailableAlert = true
                        }
                    }
                    
                    if selectedSource == .avatars {
                        AvatarPickerView(selectedAvatarID: $draftAvatarID)
                    } else if isPhotoUploadEnabled {
                        PhotosPicker("Photo Change",
                                     selection: $selectedPhotoItem,
                                     matching: .images)
                        
                        .photosPickerStyle(.inline)
                    }
                }
                .navigationTitle("Choose Avatar")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark", role: .cancel) { isAvatarPickerPresented = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") {
                            
                            if selectedSource == .avatars {
                                profileVM.avatarID = draftAvatarID
                                isAvatarPickerPresented = false
                            } else {
                                showUploadUnavailableAlert = true
                            }
                        }
                        .disabled(selectedSource == .gallery && selectedPhotoItem == nil)
                    }
                }
                .alert("Feature Unavailable", isPresented: $showUploadUnavailableAlert) {
                    Button("OK") {
                        selectedSource = .avatars
                        selectedPhotoItem = nil
                    }
                } message: {
                    Text("Custom photo uploads are temporarily unavailable. Please choose an avatar from our collection.")
                        .foregroundStyle(.red)
                }
            }
        }
    }
}


