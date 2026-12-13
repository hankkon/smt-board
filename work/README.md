# SMT 客服工作看板（多人版）

網址：https://hankkon.github.io/smt-board/work/

- 資料存在 Supabase，用 Email＋密碼登入，只有成員名單裡的人看得到、改得到。
- 這個 repo 只有程式，不含任何資料。
- 建表：在 Supabase SQL Editor 執行 `supabase-setup.sql`。
- 設定：把 `index.html` 開頭的 `window.SUPA_CFG={url:"",key:""}` 填入專案 URL 與 anon public key。
