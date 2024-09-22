//
//  my_music_appTests.swift
//  my-music-appTests
//
//  Created by Deepak Malkan on 9/21/24.
//

import Testing
@testable import my_music_app


struct my_music_appTests {

    @Test func generateTokensTest () async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
        let tokens = ExpressionProcessor.generateTokens (inputText: "Agent | Sample")
        #expect (tokens.count == 3)
    }

}
