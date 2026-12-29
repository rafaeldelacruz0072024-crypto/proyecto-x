-- Existing investments carry their own assigned_roi_percentage.
update public.plans
set status = 'inactive', updated_at = now()
where code in ('D15', 'D30');

update public.plans p
set roi_min_percentage = offer.rate, roi_max_percentage = offer.rate,
    description = offer.description, display_order = offer.position,
    status = 'active', updated_at = now()
from (values
  ('DAILY', 2.5, 1, 'Completa las cuatro tareas de cada día hábil para acreditar el rendimiento diario.'),
  ('D10', 3, 4, 'Completa 10 días hábiles consecutivos para liberar el capital y el rendimiento acumulado.')
) as offer(code, rate, position, description)
where p.code = offer.code;

insert into public.plans
  (code, name, description, roi_min_percentage, roi_max_percentage,
   duration_business_days, payout_mode, capital_release_mode, min_amount, display_order)
values
  ('D5', 'Nodo 5 días', 'Completa 5 días hábiles consecutivos para liberar el capital y el rendimiento acumulado.',
   5, 5, 5, 'maturity', 'maturity', 10, 2),
  ('D7', 'Nodo 7 días', 'Completa 7 días hábiles consecutivos para liberar el capital y el rendimiento acumulado.',
   4, 4, 7, 'maturity', 'maturity', 10, 3);

-- Keep retired plan details visible in the owner's task and certificate views.
create policy plans_read_retired_contracts on public.plans for select to authenticated
using (status = 'inactive' and exists (
  select 1 from public.investments i
  where i.plan_id = plans.id and i.user_id = (select auth.uid())
));
