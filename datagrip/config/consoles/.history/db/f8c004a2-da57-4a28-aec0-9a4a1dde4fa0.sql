delete
from        tenants
where       name ilike 'tenant-%';
;-- -. . -..- - / . -. - .-. -.--
delete
from        tenants
where       name ilike '%-name';
;-- -. . -..- - / . -. - .-. -.--
delete
from        tenants
where       name ilike '01a29%';
;-- -. . -..- - / . -. - .-. -.--
select      *
from        tenants;
;-- -. . -..- - / . -. - .-. -.--
select      *
from        routes;
;-- -. . -..- - / . -. - .-. -.--
select      *
from        routes r
left join   tenants t
    on      r.tenant_id = t.id;
;-- -. . -..- - / . -. - .-. -.--
select      t.name
,           *
from        routes r
left join   tenants t
    on      r.tenant_id = t.id;