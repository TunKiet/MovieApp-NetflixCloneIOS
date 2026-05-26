//
//  YoutubeSearchResponse.swift
//  Netflix Clone
//
//  Created by Mac OS 13 on 19/05/2026.
//

import Foundation



struct YoutubeSearchResponse: Codable {
    let items: [VideoElement]
}


struct VideoElement: Codable {
    let id: IdVideoElement
}


struct IdVideoElement: Codable {
    let kind: String
    let videoId: String
}
