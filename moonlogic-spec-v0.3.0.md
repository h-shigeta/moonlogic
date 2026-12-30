# Moonlogic 仕様書 v0.3.0

**基準日:** 2026-12-30  
**対象実装:** `moonlogic` v0.3.0（実験版）  
**参照する構文仕様:** t3-form v0.9.3  
**状態:** 2026-11-21版現行仕様を独立t3への移行・公開準備に合わせて更新した開発仕様。

> 既存の語彙・利用方式を維持し、Readerを独立したt3パッケージへ移行する。Racket 8.16で実行検証済み。

## 1. 概要・設計方針

Moonlogicは、**t3-formによるS式のインデント記法**と、Racketの上に構築した**簡潔な語彙（マクロ・関数）**を組み合わせた、Racketベースの言語環境である。

- スローガン：**Less typing, more coding**
- Racketの評価・マクロ展開・モジュール機構を再利用する。
- t3-formは意味論を持たない独立の構文形式として扱い、Moonlogic固有の語彙と分離する。
- 追加語彙を使わず、t3-formだけを使用するモードも提供する。
- 通常のRacketのソースから追加語彙だけを読み込めるようにする。
- 初期公開の対象は`#lang`としての実行と基本語彙までとし、独自REPLやGUI編集機能は必須条件としない。

Moonlogicは現段階では、独立したコンパイラや別個の型システムを備えた言語ではない。Racketへの構文・ライブラリ拡張として実装する。

## 2. 言語指定と利用形態

| 形式 | ソース構文 | 標準環境・利用可能な語彙 |
|---|---|---|
| `#lang moonlogic` | t3-form | Racketの基本的な語彙＋Moonlogic語彙。中置算術マクロ`=`を使用 |
| `#lang moonlogic/syntax-only` | t3-form | 通常の`#lang racket`の語彙。Moonlogicの追加語彙は自動導入しない |
| `#lang racket` と `(require moonlogic/vocabulary)` | RacketのS式 | Racketの通常の語彙＋Moonlogic語彙。ただし中置算術マクロは`infix=`という名前で提供 |

### 2.1 `#lang moonlogic`

```text
#lang moonlogic

fn (square x)
	= x * x

prn (square 5)
```

`t3-form`では行頭のインデントに**実際のTAB文字**を使う。上の例の`= x * x`は、以下のRacket形式に相当する。

```racket
(fn (square x)
  (= x * x))

(prn (square 5))
```

このモードの`=`はRacket標準の数値等値判定ではなく、Moonlogicの**算術式用マクロ**である。等値判定は`equal?`などを使うか、必要な述語を別名で導入する。

### 2.2 `#lang moonlogic/syntax-only`

```text
#lang moonlogic/syntax-only

define (square x)
	* x x

displayln (square 5)
```

入力をt3-formとして読む点は同じだが、`fn`、`var`、`f.`、`prn`等は自動的には提供されない。`=`はRacket本来の数値等値判定である。

### 2.3 通常のRacketから語彙を使用

```racket
#lang racket
(require moonlogic/vocabulary)

(fn (square x)
  (infix= x * x))

(prn (square 5))
```

`#lang racket`が標準で`=`を提供するため、`moonlogic/vocabulary`はMoonlogicの中置算術マクロを**`infix=`**として公開する。既存の`=`は置き換えない。`var`や`f.`など、内部で中置マクロを使う語彙の動作はそのまま利用できる。

元の識別子`=`を含む語彙一式を選択的に読み込む場合は、`moonlogic/vocabulary/full`を使える。

```racket
#lang racket
(require (rename-in
          (only-in moonlogic/vocabulary/full =)
          [= ml:=]))

(ml:= 10 + 20 * 3) ; => 70
(= 10 10)         ; => #t（Racket標準）
```

## 3. t3-formの適用範囲

Moonlogicの2つの`#lang`は、独立t3パッケージの共通Readerを使用する。**t3-formそのものの規範的な仕様は独立した「t3-form 仕様書 v0.9.3」に従う。** 本節は利用者向けの要約である。

### 3.1 通常行と階層

- 1通常行は、その行のdatum列を1つのリストに包む。
- 行頭TABの数が深さを決定し、通常行は1段上の親リストへ追加される。
- 同じ深さの通常行は兄弟となり、順序を保つ。
- 深さを2段以上増やした場合、不足する中間リストを自動生成する。

```text
foo a
	bar b
	baz c
```

```scheme
(foo a (bar b) (baz c))
```

```text
a
	b
			c
```

```scheme
(a (b ((c))))
```

### 3.2 ドット行

- ドット行は行頭TABの後の`. `で始まり、1個以上のdatumを持つ。
- ドット行自体はリストを生成せず、**同じ深さの通常行と同じ親リスト**へdatumを直接追加する。
- 追加先となる親より1段深く記す。
- ドット行は新しい親コンテキストを開かない。後から古い枝を遡って変更しない。
- 自動生成された中間リストも、ドット行の追加先になる。

```text
foo a
	bar b
	. c
	baz d
	. e
```

```scheme
(foo a (bar b) c (baz d) e)
```

以下のようにドット行の後に深くインデントした場合、必要な中間リストを新たに作る。

```text
foo
	bar
	. x
		baz
```

```scheme
(foo (bar) x ((baz)))
```

### 3.3 複数トップレベルフォーム

```text
define x 10
+ x 1
```

文書は、順序付けられた2個のフォーム`(define x 10)`、`(+ x 1)`を表す。Readerが外側に`begin`を自動追加することはない。空文書は0フォームとなる。

### 3.4 字句規則・制約

| 項目 | 現行仕様 |
|---|---|
| 文字コード | UTF-8 |
| 改行 | LF・CRLFを受理 |
| 行頭インデント | TABのみ。最初の有効通常行は深さ0 |
| データ部 | RacketのS式Readerによるdatum列。行内の括弧・引用記法などを利用可能 |
| TAB | 行頭インデント、文字列・引用シンボル・コメント内部では許可。通常のトークン間では禁止 |
| 空行・`;`コメント行 | 構文木・編集コンテキストには影響しない |
| 物理行をまたぐ文字列・括弧 | 初期仕様では非対応 |
| トップレベルのatom・空リスト | 現行t3-formの表現対象外 |

### 3.5 t3-form構文エラー

| コード | 意味 |
|---|---|
| `E001` | 最初の有効通常行が深さ0ではない |
| `E002` | 有効行の行頭インデントにTAB以外の空白が混在 |
| `E003` | 不正なデータ構文、または空のドット行 |
| `E004` | ドット行の親リストが存在しない（深さ0のドット行を含む） |
| `E005` | 文字列・括弧などが同一物理行内で閉じられない |
| `E006` | 行頭インデント以外の、字句内部ではない位置にTABが出現 |

深さ0の`. a`によってトップレベルatomを作る案は**将来候補**であり、v0.9.3では`E004`となる。

## 4. Moonlogic基本語彙

現行の語彙実装はv0.2.0の語彙実装 `private/vocabulary-core.rkt` を変更せず維持する。

### 4.1 語彙一覧

| 語彙 | 形式・主な用途 |
|---|---|
| `fn` | `(fn (name args ...) body ...)`：関数定義 |
| `var` | `(var name <- expr)` / `(var name = infix ...)` / 複数値定義 |
| `f.` | `(f. args ... -> body ...)` / `(f. args ... = infix ...)`：無名関数 |
| `=` | 算術式を中置記法で記述するマクロ |
| `?` | 比較・論理式の中置記法、全称・存在条件 |
| `@` | リスト、ベクタ、ハッシュ、手続きへの汎用参照 |
| `!` | 変数・入れ子の要素の更新 |
| `dict` | シンボル等をキーとするハッシュの生成 |
| `make-table` | 列名を指定した行ハッシュのリストを生成 |
| `pr` | 値を連続表示（改行なし） |
| `prn` | 値を連続表示して改行 |

以下の例は、**特に断りがなければ通常のS式による語彙の呼び出し例**である。`#lang moonlogic`では同じフォームをt3-formで記述する。

### 4.2 定義：`fn`・`var`

```racket
(fn (add x y) (= x + y))
(var n <- (add 2 3))
(var total = 1 + 2 * 3)
(var x y <- (values 10 20))
```

- `fn`はRacketの関数定義`define`相当。
- `var name <- expr`は値を定義する。
- `var name = ...`は中置算術式を評価して定義する。
- `var x y ... <- expr`は複数値を`define-values`で受け取る（2変数以上）。

### 4.3 無名関数：`f.`

```racket
(map (f. x = x * x) '(1 2 3))
(map (f. x y = x + y) '(1 2) '(3 4))
(f. x -> (displayln x) (+ x 1))
```

- `->`は1個以上の本体式を持つ`lambda`を作る。
- `=`は中置算術式を本体とする`lambda`を作る。
- 現行の添付語彙には`(f. args ... ? condition ...)`という形式は**実装されていない**。

### 4.4 算術式：`=` / `infix=`

```racket
(= 10 + 20 * 3)       ; 70
(= (10 + 2) * 3)      ; 36
(= 20 * 6 mod 4)      ; 0
(= 10 - 3 - 2)        ; 5
(= - 2 * 3)           ; -6
```

- 演算子：`+`、`-`、`*`、`/`、`mod`。
- 優先順位：`*`・`/`・`mod`が`+`・`-`より高い。同一優先順位は左結合。
- 単項`+`・`-`に対応する。
- 括弧でグループを作れる。
- 単独のRacket式も使用可能。`(% procedure arg ...)`は関数呼び出しをそのまま利用するためのエスケープとして扱う。
- `#lang racket`で`moonlogic/vocabulary`を利用する場合、同じ機能の公開名は`infix=`。

### 4.5 条件式：`?`

```racket
(? 1 + 2 * 3 == 7 and 4 > 2)
(? not 1 > 2)
(? ∀ x ∈ '(2 4 6) (x mod 2 == 0))
(? ∃ x ∈ '(1 3 4) (x > 3))
```

- 比較演算子：`==`、`!=`、`<`、`<=`、`>`、`>=`。
- `==`・`!=`は`equal?`に基づく等価・非等価として展開する。
- 論理結合：`and`、`or`、単項`not`。
- `∀ ... ∈ ...`は`andmap`、`∃ ... ∈ ...`は`ormap`を使う。
- 英語表記`for-all ... in ...`、`for-some ... in ...`も使用可能。
- 比較演算子の両辺には、前述の算術式解析が適用される。

### 4.6 コレクション参照：`@`

```racket
(var user <- (dict [name "Alice"] [score 10]))
(@ user name)               ; "Alice"
(var key-name <- 'score)
(@ user ,key-name)          ; 10
(@ '(10 20 30) 1)         ; 20
```

参照先の種類により、以下を呼び分ける。

| 対象 | 参照処理 |
|---|---|
| リスト | `list-ref` |
| ベクタ | `vector-ref` |
| ハッシュ | `hash-ref` |
| 手続き | キーを引数とした手続き呼び出し |

キーは原則として**字句上の値を引用したリテラル**として扱う。`,key-name`（`unquote`記法）は変数による動的キー参照を意味する。`(@ data user score)`のような連続指定で入れ子参照が可能。

### 4.7 更新：`!`

```racket
(var score = 10)
(! score += 5)

(var user <- (dict [score 10]))
(! (@ user score) += 5)
(! (@ user score) <- 20)
```

- 対象は変数名、または`(@ root key ...)`形式の参照。
- 演算形式：`=`、`+=`、`-=`、`*=`、`/=`、`<-`、`←`、および単一の値式による更新。
- 入れ子のリスト・ベクタ・ハッシュ更新は、変更後の構造を生成し、根本の変数へ`set!`する。
- 更新時はcopy-on-write的に新しい構造を返し、元の可変コレクションへの別名参照を直接変更しない設計。
- 代入演算子の`=`と、算術マクロ`=`は文脈によって役割が異なる。

### 4.8 データ生成：`dict`・`make-table`

```racket
(dict [name "Alice"] [score 10])
(dict #:mutable [score 3])

(make-table [id name]
            [1 "Alice"]
            [2 "Bob"])
```

- `dict`はキーと値のペアからハッシュを作る。既定ではimmutable、`#:mutable`でmutable。
- `make-table`は、列名をキーとする行ハッシュを格納した**リスト**を作る。既定では各行のハッシュがimmutableで、`#:mutable`ではmutableとなる。
- 列数と値数が一致しない行ではエラーとなる。

### 4.9 出力：`pr`・`prn`

```racket
(pr "hello" "," "world")
(prn "hello" "," "world")
```

どちらも`display`で値を出力し、`prn`のみ最後に改行する。戻り値は`(void)`。

### 4.10 現行語彙に含まれないもの

- `const` の定数定義（検討候補）。
- `:`を`define`の別名にする構文。
- 日本語キーワードを専用に追加した構文。
- `f.`に対する条件式形式`?`（既存の構想としては存在するが、提供ソースには未実装）。
- 独自の型システム、実行時ランタイム、モジュール規則。

## 5. Reader APIと実装構成

### 5.1 Reader API

独立したRacketパッケージ `t3` の公開APIを利用する。

```racket
(require t3)
(read-t3 (open-input-string "foo\n\tbar 1"))
;; => '((foo (bar 1)))
(map syntax->datum
     (read-t3-syntax (open-input-string "foo\n\tbar 1")
                     #:source 'sample.t3))
;; => '((foo (bar 1)))
```

Racketモジュールとして解釈する場合は `syntax/module-reader` に
Syntax Objectの列を渡す。旧版の内部API名は互換アダプター
`private/t3-reader.rkt` に保持する（外部向け安定APIではない）。

- `read-t3-forms`／`read-t3`：t3の `read-t3` に委譲。
- `read-t3-syntax-forms`：t3の `read-t3-syntax` に委譲し `#:source` を渡す。
- 診断の判別にはt3の `exn:fail:t3?` と `exn:fail:t3-code` を用いる。旧版の
  エラーメッセージ文字列に依存しない。

### 5.2 モジュール構成（v0.3.0）

```text
moonlogic/
├── moonlogic.org
├── info.rkt
├── main.rkt
├── lang/reader.rkt
├── syntax-only/lang/reader.rkt
├── vocabulary.rkt
├── vocabulary/full.rkt
├── private/
│   ├── t3-reader.rkt          # t3への互換アダプター
│   └── vocabulary-core.rkt
├── examples/
├── tests/
├── scribblings/
├── moonlogic-spec-v0.3.0.md
├── README.md
├── README.ja.md
├── CHANGELOG.md
├── VALIDATION.md
└── LICENSE
```

- `lang/reader.rkt`：`#lang moonlogic` の読み込み。
- `syntax-only/lang/reader.rkt`：`#lang moonlogic/syntax-only` の読み込み。
- `main.rkt`：Racket標準語彙とMoonlogic語彙の組み合わせを公開（標準 `=` を除き中置 `=` を公開）。
- `vocabulary.rkt`：通常のRacket向けに `infix=` を公開。
- `vocabulary/full.rkt`：元の `=` 名を含む完全な語彙を公開。
- `private/vocabulary-core.rkt`：v0.2.0の語彙実装を維持。
- `private/t3-reader.rkt`：独立t3を利用する薄い互換アダプター。Readerを重複実装しない。
- `moonlogic.org`：実装、テスト、例、メタデータ、README、Scribbleおよび本仕様書の原本。

### 5.3 パッケージ情報

- `collection`: `"moonlogic"`
- 公開リリース: v0.3.0。Racket package metadata の `version`: `"0.3"`（Racketの版番号形式に合わせる）
- 実行時依存：`base`、`t3`（0.9.3以上）
- ビルド・テスト依存：`rackunit-lib`、`scribble-lib`、`racket-doc`
- Scribble：`scribblings/moonlogic.scrbl`（複数ページ）
- ライセンス：MIT

## 6. インストール・利用・検証

パッケージカタログ登録前はGitHubから次の順でインストールする。

```sh
raco pkg install --auto https://github.com/h-shigeta/t3.git
raco pkg install --auto https://github.com/h-shigeta/moonlogic.git
```

t3がインストール済みなら1行目は不要である。moonlogicのローカルチェックアウトからは
2行目の代わりに `raco pkg install --auto --name moonlogic --copy .` を実行できる。

検証とドキュメント参照：

```sh
raco test -p moonlogic
raco docs moonlogic
```

開発上の変更は `moonlogic.org` を編集し、次のコマンドで生成する。
生成ファイルは配布物にも含める。

```sh
emacs --batch -Q --eval "(require 'org)" --eval "(require 'ob-tangle)" --eval '(org-babel-tangle-file "moonlogic.org")'
```

実行結果は [VALIDATION.md](VALIDATION.md) を参照。

## 7. 公開範囲と今後の課題

### 7.1 今回の公開対象

- 2つの `#lang` と独立して利用できる語彙モジュール。
- 独立t3 0.9.3以降の互換Readerによるt3-form入力。
- 既存語彙（v0.2.0から意味論を変更しない）、テスト、実行例。
- 英語・日本語README、英語Scribbleマニュアル、MITライセンス。

### 7.2 制約

- t3-formはリスト構造の表面記法であり、字面の完全な往復性は保証しない。
- トップレベルのatom、空リスト、複数物理行のdatum等はt3 0.9.3では対象外。
- `#lang` の行はRacketの言語指定であり、t3文書中のdatumではない。
- `const`、日本語構文や `:` の別名、`f.` の条件式形式は未実装。

### 7.3 将来の構想（未実装・非規範）

- 追加語彙や用途別ライブラリ。定数定義 `const` は検討候補。
- Moonlogic専用REPL、Expeditorによる構造編集、DrRacket編集支援。
- t3-formの新しい表記は独立したt3側で仕様化する。

## 8. 仕様と実装の位置づけ

| 区分 | 状況 |
|---|---|
| t3-form v0.9.3構文仕様 | 独立仕様。moonlogicから参照 |
| Moonlogic基本語彙と3利用方式 | 実装済み、Racket 8.16で検証 |
| 旧Readerの重複実装 | 削除し独立t3へ委譲 |
| Scribble・README・仕様書 | Org原本から生成 |
| ライセンス | MIT |
| Racket公式パッケージカタログ | 別途登録予定 |
| 専用REPL等 | 将来構想 |

## 9. 参照資料

1. [t3-form 仕様書 v0.9.3](https://github.com/h-shigeta/t3/blob/main/t3-form-spec-v0.9.3.md)。
2. Moonlogic v0.2.0（2026-11-15試作版、2026-11-21文書化版）。
3. 本リポジトリの `moonlogic.org`、`CHANGELOG.md`、`VALIDATION.md`。

*本書はv0.3.0の実装を基準とする開発仕様であり、安定版を宣言するものではない。*
