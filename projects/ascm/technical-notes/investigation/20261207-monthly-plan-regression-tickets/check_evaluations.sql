-- ASCI 本番確認用：taken がプランのチケット数を超えた charge の評価データを一覧する
-- 実行先：Bizmates 本番DB / Zipan 本番DB（読み取りのみ。MySQL 8 / Metabase のネイティブクエリで実行可）
-- 見方：
--   counted_by_batch = 1     … 月次バッチが taken として数える評価の条件（ticket_type / status / result）に当てはまる行
--                              ※バッチは月ごとの期間でも絞るため、ここは「数えられる候補」。charge 全体を通して見る用
--   counted_on_ticket >= 2   … 1枚のチケットに、数えられる候補の評価が2行以上ある（超過の原因の候補）
--   その中に status = 0 があれば ASCI-31 のパターン、status = 1 が2行なら ASCI-32 のパターン

-- ===== Bizmates 本番DB用 =====
SELECT
    sp.charge_id,
    sp.student_id,
    t.id                AS ticket_id,
    e.id                AS evaluation_id,
    e.lesson_datetime,
    e.result,
    e.status,
    e.revert_status,
    CASE WHEN e.ticket_type = 3 AND e.status IN (0, 1) AND e.result IN (0, 1, 2, 3, 4)
         THEN 1 ELSE 0 END AS counted_by_batch,
    SUM(CASE WHEN e.ticket_type = 3 AND e.status IN (0, 1) AND e.result IN (0, 1, 2, 3, 4)
             THEN 1 ELSE 0 END) OVER (PARTITION BY t.id) AS counted_on_ticket
FROM trn_student_product sp
JOIN mst_product mp     ON mp.product_id = sp.product_id
                       AND mp.lesson_type = 2
                       AND mp.product_id NOT IN (61, 62, 63, 64)
JOIN trn_charge c       ON c.id = sp.charge_id AND c.status = 1 AND c.paid = 1
JOIN trn_ticket t       ON t.student_product_id = sp.id AND t.ticket_type = 3
LEFT JOIN trn_evaluation e ON e.ticket_id = t.id AND e.student_id = t.student_id
WHERE sp.main_product = 1
  AND sp.status IN (0, 1)
  AND sp.charge_id IN (3205329)
ORDER BY sp.charge_id, counted_on_ticket DESC, t.id, e.lesson_datetime;

-- ===== Zipan 本番DB用 =====
SELECT
    sp.charge_id,
    sp.student_id,
    t.id                AS ticket_id,
    e.id                AS evaluation_id,
    e.lesson_datetime,
    e.result,
    e.status,
    CASE WHEN e.ticket_type = 3 AND e.status IN (0, 1) AND e.result IN (0, 1, 2, 3, 4)
         THEN 1 ELSE 0 END AS counted_by_batch,
    SUM(CASE WHEN e.ticket_type = 3 AND e.status IN (0, 1) AND e.result IN (0, 1, 2, 3, 4)
             THEN 1 ELSE 0 END) OVER (PARTITION BY t.id) AS counted_on_ticket
FROM trn_student_product sp
JOIN mst_product mp     ON mp.product_id = sp.product_id
                       AND mp.lesson_type = 2
                       AND mp.product_id NOT IN (61, 62, 63, 64)
JOIN trn_charge c       ON c.id = sp.charge_id AND c.status = 1 AND c.paid = 1
JOIN trn_ticket t       ON t.student_product_id = sp.id AND t.ticket_type = 3
LEFT JOIN trn_evaluation e ON e.ticket_id = t.id AND e.student_id = t.student_id
WHERE sp.main_product = 1
  AND sp.status IN (0, 1)
  AND sp.charge_id IN (13593, 13788, 15023, 12658)
ORDER BY sp.charge_id, counted_on_ticket DESC, t.id, e.lesson_datetime;
