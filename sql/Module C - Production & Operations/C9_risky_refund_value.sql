--Objective: For each supplier, calculate the total refund amount issued on their products, the refund rate as a percentage of total revenue and rank suppliers by refund exposure. Then compute a rolling refund total to identify whether specific suppliers have worsening refund trends.

--Base dataset combining supplier revenue and refunded returns
with refund_base as (
  select
    s.supplier_name,
    oi.order_id,
    oi.product_id,
    oi.line_total,
    r.resolved_date,
    r.refund_amount
  from products p
  inner join suppliers s
    on p.supplier_id = s.supplier_id
  inner join order_items oi
    on oi.product_id = p.product_id
  left join returns r
    on r.order_id = oi.order_id
    and r.return_status = 'refunded'
),

--Revenues and refunds per supplier
supplier_refund as (
  select
    supplier_name,
    sum(line_total) as total_revenues,
    coalesce(sum(refund_amount), 0) as total_refunds,
    round(
      100.0 * coalesce(sum(refund_amount), 0) / nullif(sum(line_total), 0),
      2
    ) as refund_rate_pct,
    dense_rank() over (
      order by coalesce(sum(refund_amount), 0) / nullif(sum(line_total), 0) desc
    ) as refund_rank
  from refund_base
  group by supplier_name
),

--Monthly refund per supplier
monthly_refund as (
  select
    supplier_name,
    date_trunc('month', resolved_date)::date as refund_month,
    sum(refund_amount) as total_refunds
  from refund_base
  where resolved_date is not null
    and refund_amount is not null
  group by
    supplier_name,
    date_trunc('month', resolved_date)::date
),

--Rolling refund total
--The interval between mr.refund_month is not exactly one month, hence this is a general rolling sum
rolling_refund as (
  select
    mr.supplier_name,
    mr.refund_month,
    sum(total_refunds) over (
      partition by mr.supplier_name
      order by mr.refund_month
      rows between 2 preceding and current row
    ) as rolling_total_refund
  from monthly_refund mr
)

--These two queries target different types of analysis, for this reason they are splitted:

--select *
--from rolling_refund
--order by supplier_name, refund_month;

--select *
--from supplier_refund
--order by refund_rank, supplier_name;
