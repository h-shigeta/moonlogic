# moonlogic v0.3.0 検証記録

実施日: 2026-12-30。環境: Linux x86_64、Racket 8.16 [CS]、GNU Emacs 30.1。

- 旧 v0.2.0 の元のZIPを展開し、コードの変更なしで検証: **74 tests passed**。
- t3 0.9.3（GitHubコミット
  [e991cde](https://github.com/h-shigeta/t3/commit/e991cde88608418573d5075e6381f0384d25ed75)）の
  実装ファイルを照合。独立t3をクリーン環境に先にインストールした後、
  moonlogicを名前・バージョン指定の依存関係によってインストール。
- Readerをt3へ移行し、旧テストの診断判定を構造化エラーコードに対応させ、
  APIの別名・構文の位置情報・診断の統合試験を追加。
- 変更後のテスト: **83 tests passed**（旧74件＋追加9件）。
- `#lang moonlogic`、`#lang moonlogic/syntax-only`、
  `#lang racket` + `require` の3例を実行し、期待する出力を確認。

実際のテストでは非標準ディレクトリに展開したRacketの設定を維持するため
`raco test --direct -p moonlogic` を用いた。通常の環境では
`raco test -p moonlogic` を利用できる。

Racketのパッケージバージョン検査で末尾の0を持つ "0.3.0" が不正となることを確認したため、メタデータを等価の "0.3" とし、依存関係検査が成功することを確認した。公開リリース名はv0.3.0。

語彙本体はv0.2.0から変更していない。Racket公式パッケージカタログへの
登録、Windows/macOS上の動作確認は今回の検証に含めない。

## 最終配布版の再検証

- Emacs Org Babelで30コードブロックをtangleし、全生成ファイルのバイト一致を確認。
- 新規のユーザーパッケージ領域にt3とmoonlogicをコピーインストールし、
  `raco setup --check-pkg-deps --pkgs t3 moonlogic` が正常終了。
- `raco test --direct -p moonlogic`：**83 tests passed**。
- 3つのサンプルおよび英語READMEの4例をそのまま実行し期待値に一致（25、25、49、15）。
- Scribble複数ページHTMLマニュアルを生成し、11個の公開語彙の定義アンカーを確認。
  検証環境に標準Racket文書の生成済み索引がないため、標準ライブラリとRacket Guideへの
  相互参照警告は出たが、moonlogic自身の定義アンカーおよびt3文書への参照に未解決警告はなかった。
