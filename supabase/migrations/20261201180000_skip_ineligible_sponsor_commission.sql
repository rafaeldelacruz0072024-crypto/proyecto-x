create or replace function private.pay_direct_referral_commission()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  sponsor_id uuid;
  commission numeric(18,2);
begin
  if new.exclude_referral_rewards or upper(new.status) is distinct from 'ACTIVE' or coalesce(new.is_referral_commission_paid,false)
    or not coalesce(new.amount>0,false) then return new; end if;
  if tg_op='UPDATE' and upper(old.status)='ACTIVE' then return new; end if;
  if exists (select 1 from public.transactions where type='REFERRAL_COMMISSION'
       and (investment_id=new.id or reference_id=new.id::text)) then return new; end if;

  select referred_by into sponsor_id from public.profiles where id=new.user_id;
  if sponsor_id is null or sponsor_id=new.user_id then return new; end if;
  -- Only the sponsor needs an active cycle to earn the referral reward.
  perform 1 from public.investments i where i.user_id=sponsor_id
    and upper(i.status)='ACTIVE' order by i.id limit 1 for share;
  if not found then return new; end if;
  commission := round(new.amount*0.10,2);
  if commission<=0 then return new; end if;

  update public.profiles set wallet_balance=coalesce(wallet_balance,0)+commission,updated_at=now()
  where id=sponsor_id;
  insert into public.transactions(user_id,investment_id,type,amount,status,description,reference_id)
  values(sponsor_id,new.id,'REFERRAL_COMMISSION',commission,'COMPLETED','Indicación directa 10% por activación',new.id::text);
  update public.investments set is_referral_commission_paid=true where id=new.id;
  return new;
end;
$$;
