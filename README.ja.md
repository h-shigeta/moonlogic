# Moonlogic 0.3.0

[English README](README.md) · [現行仕様書](moonlogic-spec-v0.3.0.md)

**Less typing, more coding.**

Moonlogicは、[t3-form](https://github.com/h-shigeta/t3) による
TABインデント記法と簡潔な追加語彙を組み合わせたRacket用の言語拡張です。
独自の評価系・型システムを作るのではなく、Racketのモジュール・マクロ機構を利用します。

## インストール

公式パッケージカタログへの登録までは、先にt3をインストールしてください。

```sh
raco pkg install --auto https://github.com/h-shigeta/t3.git
raco pkg install --auto https://github.com/h-shigeta/moonlogic.git
```

既にt3を導入済みなら2行目だけで構いません。ローカルのmoonlogicを導入する場合は、
2行目の代わりにパッケージのルートで `raco pkg install --auto --name moonlogic --copy .`
を実行します。Racketのパッケージ版番号は末尾の0を省いた `0.3` です（公開リリース名はv0.3.0）。

## 三つの利用方式

- `#lang moonlogic`：t3記法とMoonlogicの語彙。
- `#lang moonlogic/syntax-only`：t3記法とRacket標準語彙。
- 通常の `#lang racket` + `(require moonlogic/vocabulary)`：S式と追加語彙。

```text
#lang moonlogic

fn (square x)
	= x * x

prn (square 5)
```

実際のTAB文字でインデントし、`racket file.rkt` で実行すると `25` が表示されます。

通常のRacketで使う例：

```racket
#lang racket
(require moonlogic/vocabulary)
(fn (square x) (infix= x * x))
(var n = 1 + 2 * 3)
(prn (square n)) ; 49
```

Racketの数値等値判定 `=` を保持するため、通常のRacketでは中置式マクロを
`infix=` として公開します。

## 語彙とドキュメント

定義（`fn`, `var`, `f.`）、中置演算（`=`, `?`）、
参照・更新（`@`, `!`）、データ構築（`dict`, `make-table`）、
出力（`pr`, `prn`）を提供します。
更新は根となる変数の再束縛とcopy-on-writeによって行います。

インストール後、`raco docs moonlogic` で英語Scribbleマニュアルを参照できます。

## 開発

`moonlogic.org` を原本とし、実装・テスト・README・Scribble・仕様書を一元管理します。
生成済みファイルはリポジトリに含めるため、利用者がEmacsを用意する必要はありません。

```sh
emacs --batch -Q --eval "(require 'org)" --eval "(require 'ob-tangle)" --eval '(org-babel-tangle-file "moonlogic.org")'
raco test -p moonlogic
```

詳細は [仕様書](moonlogic-spec-v0.3.0.md)、[CHANGELOG](CHANGELOG.md)、
[検証記録](VALIDATION.md) を参照してください。

## ライセンス

[MIT License](LICENSE)
