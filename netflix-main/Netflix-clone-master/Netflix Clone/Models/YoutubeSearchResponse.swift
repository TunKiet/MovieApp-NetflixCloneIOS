//
//  YoutubeSearchResponse.swift
//  Netflix Clone
//

import Foundation

struct YoutubeSearchResponse: Codable {
    let items: [VideoElement]?
    let error: YoutubeAPIError?
}

struct YoutubeAPIError: Codable {
    let code: Int?
    let message: String?
}

struct VideoElement: Codable {
    let id: IdVideoElement
}

struct IdVideoElement: Codable {
    let kind: String?
    let videoId: String?
}
