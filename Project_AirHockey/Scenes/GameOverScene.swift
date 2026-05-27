//
//  GameOverScene.swift
//  Project_AirHockey
//
//  Created by ATK on 18/05/2026.
//

import SpriteKit

class GameOverScene: SKScene {

    var playerScore: Int = 0
    var enemyScore: Int = 0

    override func didMove(to view: SKView) {
        backgroundColor = .black

        let resultLabel = SKLabelNode(text: playerScore > enemyScore ? "You Win!" : "You Lose")
        resultLabel.fontName = "AvenirNext-Bold"
        resultLabel.fontSize = 52
        resultLabel.fontColor = .white
        resultLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.62)
        addChild(resultLabel)

        let scoreLabel = SKLabelNode(text: "\(playerScore) : \(enemyScore)")
        scoreLabel.fontName = "AvenirNext-Bold"
        scoreLabel.fontSize = 44
        scoreLabel.fontColor = .cyan
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.48)
        addChild(scoreLabel)

        let menuLabel = SKLabelNode(text: "Back to Menu")
        menuLabel.name = "menuButton"
        menuLabel.fontName = "AvenirNext-Bold"
        menuLabel.fontSize = 32
        menuLabel.fontColor = .cyan
        menuLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.32)
        addChild(menuLabel)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        let location = touch.location(in: self)
        let tappedNodes = nodes(at: location)

        if tappedNodes.contains(where: { $0.name == "menuButton" }) {
            let menuScene = MenuScene(size: size)
            menuScene.scaleMode = scaleMode

            let transition = SKTransition.fade(withDuration: 0.4)
            view?.presentScene(menuScene, transition: transition)
        }
    }
}
