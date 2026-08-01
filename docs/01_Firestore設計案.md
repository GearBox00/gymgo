# Firestore コレクション設計案（GYMGO / トレーニング継続アプリ）

MVP を想定した構成です。実際の仕様に合わせて調整する前提の「たたき台」としてご覧ください。

---

## 1. 全体構成

```
exercises/{exerciseId}                     ← 全ユーザー共通の種目マスタ（読み取り専用）

users/{uid}                                ← プロフィール ＋ 集計値
  ├─ oneRepMaxes/{exerciseId}              ← 種目ごとの「現在の推定MAX」
  │    └─ history/{autoId}                 ← 推定MAXの更新履歴（グラフ用）
  ├─ workouts/{workoutId}                  ← 1回のトレーニング記録
  └─ badges/{badgeId}                      ← 獲得したバッジ
```

**ポイントは1つだけです。ユーザーのデータをすべて `users/{uid}` の下にぶら下げること。**
こうしておくと、セキュリティルールが「自分のuidの下だけ読み書きできる」の一行で済み、
「他人の記録が見えてしまう」という事故が構造的に起きなくなります。

---

## 2. 各コレクションの中身

### exercises/{exerciseId} — 種目マスタ

| フィールド | 型 | 内容 |
|---|---|---|
| name | string | ベンチプレス |
| nameEn | string | BENCH PRESS |
| group | string | chest / back / legs / shoulders / arms / cardio |
| priority | string | high / mid / low（◎ ○ △） |
| description | string | 説明文 |
| formTips | array\<string\> | フォームのポイント |
| videoUrl | string | 解説動画のURL |
| defaultSets | number | 推奨セット数 |
| usesWeight | bool | 自重・有酸素なら false |

> 全ユーザー共通なので、ここは**読み取り専用**にします。
> アプリ側でキャッシュすれば、起動のたびに読み込む必要もありません。

### users/{uid} — プロフィール ＋ 集計値

| フィールド | 型 | 内容 |
|---|---|---|
| displayName | string | 表示名 |
| goal | string | hypertrophy / diet |
| weeklyGoal | number | 週の目標回数 |
| intervalSeconds | number | インターバル秒数 |
| createdAt | timestamp | 登録日 |
| **stats** | map | **集計値（下記）** |

`stats` の中身

| キー | 内容 |
|---|---|
| totalSessions | 通算トレーニング回数 |
| totalVolume | 総挙上量(kg) |
| currentStreak | 連続日数 |
| longestStreak | 最長連続日数 |
| lastWorkoutDate | 最後にやった日 |
| recordUpdateCount | 推定MAXを更新した回数 |

> ### ここが設計上いちばん大事な判断です
>
> 「連続◯日」「総挙上量」「バッジ判定」は、**毎回すべての履歴を読んで計算すると読み取り課金が膨らみます。**
> 例えば1年続けたユーザーの履歴が150件あると、ホーム画面を開くだけで毎回150回の読み取りが発生します。
> 100人が1日3回開けば、それだけで **月135万回**。無料枠（1日5万回）をすぐ超えます。
>
> そこで **集計値をユーザードキュメントに保存しておき、トレーニング完了時にだけ更新する**設計にします。
> ホームを開くときの読み取りは **1回** で済みます。

### users/{uid}/oneRepMaxes/{exerciseId} — 現在の推定MAX

| フィールド | 型 | 内容 |
|---|---|---|
| kg | number | 現在の推定MAX |
| updatedAt | timestamp | 更新日 |
| source | string | workout（記録から） / measure（測定モードから） |

ドキュメントIDを種目IDそのものにしておくと、「ベンチプレスの現在値」を一発で取れます。

### users/{uid}/oneRepMaxes/{exerciseId}/history/{autoId} — 更新履歴

| フィールド | 型 | 内容 |
|---|---|---|
| kg | number | そのときの推定MAX |
| date | timestamp | 更新日 |

グラフを描くときだけ読み込みます。普段は読みません。

### users/{uid}/workouts/{workoutId} — トレーニング記録

| フィールド | 型 | 内容 |
|---|---|---|
| date | timestamp | 実施日 |
| goal | string | そのときの目的 |
| plannedExerciseIds | array\<string\> | 予定していた種目（達成率の分母） |
| achievementRate | number | 達成率 |
| volume | number | 総挙上量 |
| totalSets | number | 総セット数 |
| memo | string | 振り返りメモ |
| **logs** | array\<map\> | **種目ごとの記録（下記）** |

`logs` の1要素

```
{
  exerciseId: "bench_press",
  sets: [ {w: 52, r: 10}, {w: 52, r: 9}, {w: 50, r: 8} ]
}
```

> ### セット記録を別コレクションにしない理由
>
> 「1セット＝1ドキュメント」にすると、1日分を表示するだけで12〜16回の読み取りが必要になります。
> セットの記録は**1日分をまとめて読み・まとめて書く**ものなので、
> workouts ドキュメントの中に配列で持たせる方が、読み取り回数も課金も1/12以下になります。
>
> （1ドキュメントの上限は1MBです。1日分の記録は数KBなので、まったく問題ありません）

### users/{uid}/badges/{badgeId} — 獲得バッジ

| フィールド | 型 | 内容 |
|---|---|---|
| unlockedAt | timestamp | 獲得日 |

獲得したものだけを保存します。未獲得は「ドキュメントが無い」状態。

---

## 3. セキュリティルール（案）

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // 種目マスタ：ログインしていれば誰でも読める。書き込みは不可
    match /exercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if false;
    }

    // ユーザーデータ：自分の uid の下だけ読み書きできる
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;

      match /{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
  }
}
```

> ⚠️ ノーコードで作ると、ここが **「誰でも全員のデータを読み書きできる」設定のまま公開**されがちです。
> Firestore は初期状態が「テストモード（全開放）」で、30日で期限切れになります。
> リリース前に必ずこのルールを入れ、**テストを書いて検証**することをおすすめします。

---

## 4. 主な画面での読み取り回数

| 画面 | 読み取り回数 | 備考 |
|---|---|---|
| ホーム | 約 5回 | user 1 ＋ 今日の種目の推定MAX 4 |
| メニュー | 0〜1回 | 種目マスタはキャッシュ |
| STRENGTH | 約 20回 | 全種目の推定MAX |
| 履歴（月表示） | 約 15回 | その月の workouts |
| グラフ | 約 20回 | 選んだ種目の history |

集計値を持たせているので、**一番よく開くホームが一番軽い**構成になっています。

---

## 5. トレーニング完了時の書き込み（バッチ処理）

1回の完了で以下をまとめて書きます。**バッチ（またはトランザクション）で1回にまとめる**のが要点です。

1. `workouts/{新規}` を作成
2. 推定MAXが伸びた種目の `oneRepMaxes/{exerciseId}` を更新
3. その `history` に1件追加
4. `users/{uid}.stats` を更新（回数・総量・連続日数）
5. 新しく獲得した `badges/{badgeId}` を追加

> 連続日数の計算は `lastWorkoutDate` との差が1日なら +1、2日以上空いたら 1 に戻す、という単純な更新で足ります。
> 履歴を全部読む必要はありません。

---

## 6. 今後の拡張で気をつけたい点

| 機能 | 設計上の注意 |
|---|---|
| ランキング | 全ユーザーを読むのは不可。集計用コレクションを Cloud Functions で別途作る |
| フレンド・共有 | ユーザーデータを uid 配下に閉じているので、公開用の別コレクションが必要になる |
| ヘルスケア連携 | 端末側のデータなので、同期のタイミングと重複防止の設計が別途必要 |
| データ移行 | 種目IDを後から変えると過去の記録と繋がらなくなるため、IDは最初に確定させる |
