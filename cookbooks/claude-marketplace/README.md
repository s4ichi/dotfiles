# claude-marketplace

この dotfiles リポジトリを **Claude Code の plugin marketplace**（GitHub ホスト）として公開する cookbook。
`files/plugins/` 配下に plugin を置き、`default.rb`（mitamae レシピ）が `claude` CLI 経由で
GitHub の `s4ichi/dotfiles` を marketplace として登録し plugin を有効化する。
`./bin/install` を流すだけで、任意のマシンで `/plugin`・CLI から自分の skill/plugin が参照できる状態を再現する。

## 構成

```
.claude-plugin/
└── marketplace.json                 # カタログ（repo ルート・唯一）: plugins[] を列挙
cookbooks/claude-marketplace/
├── default.rb                       # marketplace 登録 + plugin install（レシピ）
├── README.md
└── files/
    └── plugins/
        └── s4ichi/                  # plugin の実体
            ├── .claude-plugin/
            │   └── plugin.json      # plugin manifest（version なし）
            └── skills/
                └── handoff/
                    └── SKILL.md     # skill 例: 会話を引き継ぎドキュメントに要約
```

- **marketplace** = カタログ（どの plugin があるか）。**repo ルートの** `.claude-plugin/marketplace.json`。
  GitHub shorthand（`claude plugin marketplace add s4ichi/dotfiles`）がこれを参照する。
- **plugin** = 実体。`files/plugins/<name>/`。`skills/` の他に将来 `agents/` `hooks/` `.mcp.json` `bin/` `scripts/` を足せる。
- `.claude-plugin/` にはマニフェスト（marketplace.json / plugin.json）だけを置く。`skills/` 等は plugin root 直下（`.claude-plugin/` の兄弟）。

## plugin / skill を追加する

1. skill を足す: `files/plugins/<plugin>/skills/<skill>/SKILL.md` を作る（`handoff/SKILL.md` を参考に）。
   frontmatter は `name` と `description`（必須）。任意で `argument-hint` `disable-model-invocation` など。
2. plugin を新設する場合: `files/plugins/<name>/.claude-plugin/plugin.json` を作り、
   repo ルートの `.claude-plugin/marketplace.json` の `plugins[]` に
   `{ "name": "<name>", "source": "./cookbooks/claude-marketplace/files/plugins/<name>" }` を追記。
3. install 対象にする: `default.rb` の `node[:claude_marketplace][:plugins]` に `<name>` を追加。
4. master に push して `./bin/install` を流す。

## 開発ループ

install 版は GitHub（master）から cache に copy されるため、手元の編集を試すには
install せず `--plugin-dir` でライブ読込するのが速い。

```sh
# ライブ読込で起動（install 不要）
claude --plugin-dir cookbooks/claude-marketplace/files/plugins/s4ichi

# セッション中に再読込（skills / agents / hooks / MCP / LSP）
/reload-plugins
```

install 済みの plugin に反映するには **master へ push してから** update する:

```sh
claude plugin update s4ichi@s4ichi
# もしくは marketplace ごと
claude plugin marketplace update s4ichi
```

## 手動登録（レシピを使わない場合）

```sh
claude plugin marketplace add s4ichi/dotfiles
claude plugin install s4ichi@s4ichi --scope user
# もしくは Claude Code 内で /plugin
```

clone 不要で任意マシンから登録できる。レシピ（`default.rb`）もこの GitHub 方式を使う。

## ベストプラクティス指針

- **version-less で active development**: plugin.json / marketplace entry に `version` を書かない。
  git commit SHA / ライブ参照ベースで更新検出される。明示リリースが要る段階で初めて version を入れる
  （入れた瞬間、release ごとに bump が必要になる）。
- **self-contained に保つ**: plugin は cache に copy される前提。`../` で plugin ディレクトリ外を参照しない。
  bundled ファイル参照は `${CLAUDE_PLUGIN_ROOT}`、update を跨いで残す永続データ（依存キャッシュ等）は `${CLAUDE_PLUGIN_DATA}`。
- **runtime パッケージとして設計**: skill=手順 / agent=専門role / hooks=runtime policy / MCP=外部情報 / bin・scripts=決定的ヘルパー。
  SKILL.md は短く保ち、repo 固有ロジックは `bin/` の CLI に逃がす。
- **hooks は warn-only / read-only から**始める。強くしすぎると hook failure に Claude の挙動が引きずられる。
- **security**: plugin は hooks / MCP / bin を通じて任意コード実行に近い力を持つ。review 対象は prompt だけでなく
  `hooks/` `.mcp.json` `bin/` `scripts/` と SessionStart 副作用も含める。

## レシピ（default.rb）メモ

- marketplace は GitHub shorthand（`node[:claude_marketplace][:repository]` = `s4ichi/dotfiles`）で登録。
  ローカル clone のパスには依存しない。
- 旧ローカルパス登録（directory ソース）が残っているマシンでは、レシピが一度
  `claude plugin marketplace remove` してから GitHub ソースで登録し直す（自動移行）。
- `claude` CLI をユーザー権限（`user node[:user]` + `HOME`）で実行。Linux の `sudo -E` 実行下でも
  ユーザーの `~/.claude` に登録される。
- `only_if "command -v claude"` で claude 未導入マシンでは skip。
- 冪等性は `known_marketplaces.json` / `installed_plugins.json` の grep（`not_if`）で担保。
  github ソースか否かは `"repo": "s4ichi/dotfiles"` の grep で判定する
  （旧 directory 登録のパスにも `s4ichi/dotfiles` が含まれるため、名前だけの grep では判定できない）。
- 更新を provision で自動化したくなったら、`node[:claude_marketplace]` に `auto_update` 属性を足し、
  有効時のみ `claude plugin update <plugin>@<name>` を回す execute を追加する（既定はオフ / 冪等優先）。
