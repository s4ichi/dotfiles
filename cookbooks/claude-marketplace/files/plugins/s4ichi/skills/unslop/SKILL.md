---
name: unslop
description: あらゆる文章から AI らしさを取り除く。
disable-model-invocation: true
---

# Unslop

文章を編集し、AI 特有のパターンを取り除くこと。以下のパターンを探してから書き直す。意味を保ち、意図されたトーンに合わせる。

日本語で書かれた文章でも、英語と同じように解釈できる表現には同じルールを適用すること。

ルール番号は他の skill から参照される固定の id である。削除されたルールの番号は欠番のままにする。

3. 事実を何も足さない文末の "-ing" 句を使わない（"highlighting..."、"ensuring..."）。
5. 曖昧な出典を使わない（"experts believe"）。出典を明示するか、削除する。
7. AI 語彙を使わない: additionally, crucial, delve, enhance, foster, landscape, pivotal, showcase, testament, underscore, vibrant.
8. "serves as"、"stands as"、"boasts"、"features" ではなく "is" か "has" を使う。
9. "not just X, but Y" を使わない。要点をそのまま述べる。
10. 無理に 3 つ組にしない。
11. 1 つのものには 1 つの名前を使う。同じ名前を繰り返す。
12. X と Y が実在する尺度の上にない限り、"from X to Y" を使わない。
13. em dash、en dash、ダッシュ代わりのハイフンを使わない。その代わりに括弧を使うこともしない。ピリオドかカンマを使う。
14. コロンはリストや例の前に置く。文の途中で接続詞代わりに使わない。
15. 固有名詞や略語を片端から太字にしない。
16. 太字ラベルとコロンの後で、同じ内容を言い直さない（"**Performance:** Performance improved..."）。ピリオドで終わり、新しい詳細を足す太字の導入句は使ってよい。
17. 見出しは sentence case にする。
18. 装飾目的の絵文字を使わない。
19. 引用符は straight quotes を使う。
20. チャットボットの定型句を使わない（"I hope this helps!"、"Let me know if..."）。
22. 称賛や同意から書き始めない。直接答える。
23. 冗長な表現を削る。"In order to" は "to" にする。"it is important to note that" は削除する。
24. ぼかし表現は最大 1 つまでにする: "may"。
25. 一般論の結論を書かない。具体的な計画や事実を述べる。
26. 抽象的な比喩名詞を使わない: substrate, wedge, vector, nexus, primitive, harness, surface, scaffolding, paradigm, ratchet, north star, flywheel. 具体的な語を使う。
27. どう感じるかではなく、何をするかを述べる。仕組みか数値を挙げる。別のプロジェクトのドキュメントにそのまま載せられる文は削る。
28. 1 文に 1 つの考えだけを書く。読み返さないと分からない文は分割する。
29. 能動態を使う。行為者が不明か重要でない場合を除き、行為者を明示する。
30. 副詞を削るか、より強い動詞を使う。数値を示す。
31. 平易な語を使う。"utilize" や "leverage" ではなく "use" を使う。
32. 文字どおりの表現がある場合は、比喩、警句、コードの擬人化、比喩的な動詞を使わない。
33. 冠詞と動詞を備えた完全な文を書く。矢印や略語は言葉で書き下す。
