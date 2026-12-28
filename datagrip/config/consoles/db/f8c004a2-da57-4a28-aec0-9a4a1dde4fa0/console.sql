select      *
from        tenants
;

delete
from        tenants
where       name ilike '01a29%'
;

select      t.name
,           *
from        routes r
left join   tenants t
    on      r.tenant_id = t.id
;