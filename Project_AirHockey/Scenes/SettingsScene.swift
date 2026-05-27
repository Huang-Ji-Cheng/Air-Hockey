//
//  SettingsScene.swift
//  Project_AirHockey
//
//  Created by ATK on 19/05/2026.
//

import SpriteKit

class SettingsScene: SKScene {

    private let courtBlue = SKColor(red: 54/255, green: 100/255, blue: 156/255, alpha: 1)
    private let borderYellow = SKColor(red: 225/255, green: 230/255, blue: 50/255, alpha: 1)
    private let selectedGray = SKColor(red: 0.83, green: 0.83, blue: 0.83, alpha: 1)

    private var selectedSoundEnabled = SettingsManager.shared.isSoundEnabled
    private var selectedP1ColorIndex = SettingsManager.shared.playerOneColorIndex
    private var selectedP2ColorIndex = SettingsManager.shared.playerTwoColorIndex
    private var pausedGameScene: GameScene?

    init(size: CGSize, pausedGameScene: GameScene? = nil) {
        self.pausedGameScene = pausedGameScene
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = courtBlue

        setupCourt()
        setupSettingsControls()
    }

    private func setupCourt() {
        let border = SKShapeNode(rect: CGRect(x: 8, y: 8, width: size.width - 16, height: size.height - 16))
        border.strokeColor = borderYellow
        border.lineWidth = 8
        border.fillColor = .clear
        border.zPosition = 1
        addChild(border)
    }

    private func setupSettingsControls() {
        setupSoundControls()
        setupPaddleColorRow(label: "P1 Paddle",
                            rowName: "p1",
                            yPosition: size.height * 0.57,
                            selectedIndex: selectedP1ColorIndex)
        setupPaddleColorRow(label: "P2 Paddle",
                            rowName: "p2",
                            yPosition: size.height * 0.37,
                            selectedIndex: selectedP2ColorIndex)
        setupBottomButtons()
    }

    private func setupSoundControls() {
        let rowY = size.height * 0.79
        createTextBox(title: "Sound",
                      name: "soundLabel",
                      position: CGPoint(x: size.width * 0.25, y: rowY),
                      size: CGSize(width: size.width * 0.22, height: 84),
                      fontSize: 34)

        let controlSize = CGSize(width: size.width * 0.44, height: 84)
        let control = SKShapeNode(rectOf: controlSize, cornerRadius: 18)
        control.name = "soundControl"
        control.fillColor = .white
        control.strokeColor = .clear
        control.position = CGPoint(x: size.width * 0.65, y: rowY)
        control.zPosition = 5
        addChild(control)

        let halfWidth = controlSize.width / 2
        let onSegment = SKShapeNode(rectOf: CGSize(width: halfWidth, height: controlSize.height), cornerRadius: 18)
        onSegment.name = "soundOnButton"
        onSegment.position = CGPoint(x: -halfWidth / 2, y: 0)
        onSegment.fillColor = selectedSoundEnabled ? selectedGray : .clear
        onSegment.strokeColor = .clear
        onSegment.zPosition = 6
        control.addChild(onSegment)

        let offSegment = SKShapeNode(rectOf: CGSize(width: halfWidth, height: controlSize.height), cornerRadius: 18)
        offSegment.name = "soundOffButton"
        offSegment.position = CGPoint(x: halfWidth / 2, y: 0)
        offSegment.fillColor = selectedSoundEnabled ? .clear : selectedGray
        offSegment.strokeColor = .clear
        offSegment.zPosition = 6
        control.addChild(offSegment)

        let onLabel = createPlainLabel(title: "ON", name: "soundOnButton", fontSize: 34)
        onLabel.position = CGPoint(x: -halfWidth / 2, y: 0)
        onLabel.zPosition = 7
        control.addChild(onLabel)

        let offLabel = createPlainLabel(title: "OFF", name: "soundOffButton", fontSize: 34)
        offLabel.position = CGPoint(x: halfWidth / 2, y: 0)
        offLabel.zPosition = 7
        control.addChild(offLabel)
    }

    private func setupPaddleColorRow(label: String, rowName: String, yPosition: CGFloat, selectedIndex: Int) {
        createTextBox(title: label,
                      name: "\(rowName)Label",
                      position: CGPoint(x: size.width * 0.25, y: yPosition),
                      size: CGSize(width: size.width * 0.22, height: 84),
                      fontSize: 31)

        let startX = size.width * 0.47
        let spacing = size.width * 0.087
        let colors = SettingsManager.shared.paddleColors

        for index in colors.indices {
            let position = CGPoint(x: startX + CGFloat(index) * spacing, y: yPosition)
            let optionName = "\(rowName)Color_\(index)"

            if index == selectedIndex {
                let selectionRing = SKShapeNode(circleOfRadius: 53)
                selectionRing.name = optionName
                selectionRing.position = position
                selectionRing.strokeColor = .white
                selectionRing.lineWidth = 4
                selectionRing.fillColor = .clear
                selectionRing.zPosition = 7
                addChild(selectionRing)
            }

            let paddle = createPaddlePreview(color: colors[index].color, radius: 47, name: optionName)
            paddle.position = position
            paddle.zPosition = 8
            addChild(paddle)
        }
    }

    private func setupBottomButtons() {
        createTextBox(title: "Back",
                      name: "backButton",
                      position: CGPoint(x: size.width / 2, y: size.height * 0.17),
                      size: CGSize(width: size.width * 0.22, height: 84),
                      fontSize: 33)
    }

    private func createTextBox(title: String, name: String, position: CGPoint, size: CGSize, fontSize: CGFloat) {
        let box = SKShapeNode(rectOf: size, cornerRadius: 16)
        box.name = name
        box.fillColor = .white
        box.strokeColor = .clear
        box.position = position
        box.zPosition = 5
        addChild(box)

        let label = createPlainLabel(title: title, name: name, fontSize: fontSize)
        label.zPosition = 6
        box.addChild(label)
    }

    private func createPlainLabel(title: String, name: String, fontSize: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(text: title)
        label.name = name
        label.fontName = "AvenirNext-Heavy"
        label.fontSize = fontSize
        label.fontColor = .black
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        return label
    }

    private func createPaddlePreview(color: SKColor, radius: CGFloat, name: String) -> SKNode {
        let container = SKNode()
        container.name = name

        let paddle = SKShapeNode(circleOfRadius: radius)
        paddle.name = name
        paddle.fillColor = color
        paddle.strokeColor = .clear
        paddle.zPosition = 1
        container.addChild(paddle)

        let center = SKShapeNode(circleOfRadius: radius * 0.44)
        center.name = name
        center.fillColor = SKColor(red: 45/255, green: 95/255, blue: 150/255, alpha: 1)
        center.strokeColor = .clear
        center.zPosition = 2
        container.addChild(center)

        let star = SKShapeNode(path: makeStarPath(radius: radius * 0.28))
        star.name = name
        star.fillColor = .white
        star.strokeColor = .clear
        star.zPosition = 3
        container.addChild(star)

        return container
    }

    private func makeStarPath(radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let points = 5
        let innerRadius = radius * 0.42
        let angleStep = CGFloat.pi / CGFloat(points)
        let startAngle = -CGFloat.pi / 2

        for index in 0..<(points * 2) {
            let currentRadius = index.isMultiple(of: 2) ? radius : innerRadius
            let angle = startAngle + CGFloat(index) * angleStep
            let point = CGPoint(x: cos(angle) * currentRadius, y: sin(angle) * currentRadius)

            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        let location = touch.location(in: self)
        let tappedNodes = nodes(at: location)

        if tappedNodes.contains(where: { $0.name == "soundOnButton" }) {
            selectedSoundEnabled = true
            SettingsManager.shared.isSoundEnabled = true
            AudioManager.shared.playButtonClick()
            refreshScene()
            return
        }

        if tappedNodes.contains(where: { $0.name == "soundOffButton" }) {
            AudioManager.shared.playButtonClick()
            selectedSoundEnabled = false
            SettingsManager.shared.isSoundEnabled = false
            AudioManager.shared.stopBackgroundMusic()
            refreshScene()
            return
        }

        for index in SettingsManager.shared.paddleColors.indices {
            if tappedNodes.contains(where: { $0.name == "p1Color_\(index)" }) {
                AudioManager.shared.playButtonClick()
                selectedP1ColorIndex = index
                SettingsManager.shared.playerOneColorIndex = index
                refreshScene()
                return
            }

            if tappedNodes.contains(where: { $0.name == "p2Color_\(index)" }) {
                AudioManager.shared.playButtonClick()
                selectedP2ColorIndex = index
                SettingsManager.shared.playerTwoColorIndex = index
                refreshScene()
                return
            }
        }

        if tappedNodes.contains(where: { $0.name == "backButton" }) {
            AudioManager.shared.playButtonClick()
            goBack()
            return
        }
    }

    private func refreshScene() {
        removeAllChildren()
        setupCourt()
        setupSettingsControls()
    }

    private func goBack() {
        if let pausedGameScene {
            pausedGameScene.returnFromSettingsToPause()
            pausedGameScene.scaleMode = .resizeFill
            view?.presentScene(pausedGameScene, transition: .fade(withDuration: 0.4))
            return
        }

        let menuScene = MenuScene(size: size)
        menuScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(menuScene, transition: transition)
    }
}
