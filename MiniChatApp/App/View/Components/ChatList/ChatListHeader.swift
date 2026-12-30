//
//  ChatListHeader.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 6/27/26.
//

import SwiftUI

struct ChatListHeader: View{
    @Environment(ProfileViewModel.self) private var profileVM
    @Environment(NetworkMonitor.self) private var netMonitor
    
    var body: some View{
        VStack(alignment: .leading){
            HStack(spacing: 16) {
                if let avatarID = profileVM.avatarID {
                    AvatarView(avatarID: avatarID, size: 52)
                } else if let avatarURL = profileVM.avatarURL,
                   let url = URL(string: avatarURL) {
                    
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(Circle())
                    } placeholder: {
                        ProgressView()
                            .frame(width: 52, height: 52)
                            
                    }
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 34, weight: .heavy))
                        .frame(width: 52, height: 52)
                        .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(profileVM.username.isEmpty ? "UserName" : profileVM.username)
                        .font(.system(size: 24, weight: .bold))
                    
                    if let online = netMonitor.isConnected {
                        HStack{
                            Circle()
                                .fill(online ? .green : .gray)
                                .frame(width: 8, height: 8)
                            Text(online ? "Online" :  "Offline")
                                .font(.system(size: 12))
                                .foregroundStyle(Color(.lightGray))
                                .contentTransition(.opacity)
                                      
                        }
                        .animation(.easeInOut(duration: 3), value: online)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
    }
}



