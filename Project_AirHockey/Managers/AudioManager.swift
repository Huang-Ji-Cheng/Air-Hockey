//
//  AudioManager.swift
//  Project_AirHockey
//
//  Created by ATK on 18/05/2026.
//

import AVFoundation

final class AudioManager {

    static let shared = AudioManager()

    private var backgroundPlayer: AVAudioPlayer?
    private var soundEffectPlayers: [AVAudioPlayer] = []

    private init() {}

    func playBackgroundMusic() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        guard backgroundPlayer?.isPlaying != true else { return }

        backgroundPlayer = makePlayer(fileName: "bgm_game", fileExtension: "mp3")
        backgroundPlayer?.numberOfLoops = -1
        backgroundPlayer?.volume = 0.45
        backgroundPlayer?.play()
    }

    func stopBackgroundMusic() {
        backgroundPlayer?.stop()
        backgroundPlayer = nil
    }

    func playButtonClick() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_button_click", fileExtension: "wav")
    }

    func playPuckHit() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_puck_hit", fileExtension: "wav")
    }

    func playWallHit() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_wall_hit", fileExtension: "wav")
    }

    func playScore() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_score", fileExtension: "wav")
    }

    func playGameWin() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_game_win", fileExtension: "wav")
    }

    func playGameOver() {
        guard SettingsManager.shared.isSoundEnabled else { return }
        playSoundEffect(fileName: "sfx_game_over", fileExtension: "wav")
    }

    private func playSoundEffect(fileName: String, fileExtension: String) {
        guard let player = makePlayer(fileName: fileName, fileExtension: fileExtension) else {
            return
        }

        player.volume = 0.8
        player.play()
        soundEffectPlayers.append(player)
        soundEffectPlayers.removeAll { !$0.isPlaying }
    }

    private func makePlayer(fileName: String, fileExtension: String) -> AVAudioPlayer? {
        guard let url = audioURL(fileName: fileName, fileExtension: fileExtension) else {
            return nil
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            return player
        } catch {
            print("Failed to load audio file: \(fileName).\(fileExtension)")
            return nil
        }
    }

    private func audioURL(fileName: String, fileExtension: String) -> URL? {
        if let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) {
            return url
        }

        return Bundle.main.url(forResource: fileName,
                               withExtension: fileExtension,
                               subdirectory: "Audio")
    }
}
