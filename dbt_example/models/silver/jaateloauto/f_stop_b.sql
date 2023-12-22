SELECT *
FROM {{ source('polars_jaateloauto', 'method_b_jaateloauto') }}

--hakee polars_jaateloauto -nimisestä sourcesta taulun metod_b_jaateloauto josta ottaa select *