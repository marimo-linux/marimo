/* Marimo Linux インストール中のスライドショー */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    Timer {
        interval: 7000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    component MarimoSlide: Slide {
        property string title
        property string body
        Rectangle { anchors.fill: parent; color: "#f3f8ee" }
        Column {
            anchors.centerIn: parent
            width: parent.width * 0.8
            spacing: 18
            Image {
                source: "file:///usr/share/pixmaps/marimo-logo.png"
                width: 110; height: 110
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: title
                font.pixelSize: 26; font.bold: true
                color: "#1f5a2b"
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
            Text {
                text: body
                font.pixelSize: 16
                color: "#33443a"
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.3
            }
        }
    }

    MarimoSlide {
        title: "Marimo Linux へようこそ"
        body: "Arch Linux をベースにした、はじめやすいディストリビューションです。\nインストールが終わるまで、少しお待ちください。"
    }
    MarimoSlide {
        title: "日本語入力はすぐに使えます"
        body: "Mozc がはじめから設定済みです。\n「半角/全角」キーまたは Ctrl+Space で日本語入力に切り替えられます。"
    }
    MarimoSlide {
        title: "アプリを追加するには"
        body: "「Discover」からアプリを探してインストールできます。\nターミナルに慣れている方は pacman も使えます。"
    }
    MarimoSlide {
        title: "最新のソフトウェア"
        body: "ローリングリリースなので、更新するだけでいつも最新の状態を保てます。"
    }

    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
