with staging as (
    select * from {{ ref('stg_subscriptions') }}
),

months as (
    select 
        generate_series(
            date_trunc('month', min(starts_at)), 
            date_trunc('month', max(starts_at)) + interval '2 years', 
            interval '1 month'
        )::date as month_date
    from staging
),

monthly_snapshot as (
    select
        m.month_date,
        -- Finding the last day of the month for precise ARR calculation
        (date_trunc('month', m.month_date) + interval '1 month' - interval '1 day')::date as last_day_of_month,
        s.account_id,
        s.subscription_id,
        s.arr_usd
    from months m
    cross join staging s
    where 
        -- Subscription must be active ON the final day of the month. This should control the error in subscription_id = 643ba93d536c92j2cdd89859475f9ak8
        s.starts_at <= (date_trunc('month', m.month_date) + interval '1 month' - interval '1 day')::date
        and (s.ends_at is null or s.ends_at >= (date_trunc('month', m.month_date) + interval '1 month' - interval '1 day')::date)
)

select 
    month_date,
    account_id,
    sum(arr_usd) as total_arr
from monthly_snapshot
group by 1, 2