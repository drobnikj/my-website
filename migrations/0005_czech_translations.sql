-- Fill in Czech names and descriptions. The seed stored the English text in both columns.
-- Rows already edited by hand are left alone.
UPDATE destinations SET name_cs = 'Island', description_cs = 'Země ohně a ledu — sopečné krajiny, ledovce, vodopády a nekonečné obzory z dronu.' WHERE id = 'iceland' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Kanadské Skalnaté hory', description_cs = 'Tyrkysová jezera, mohutné vrcholy a nedotčená divočina v Britské Kolumbii a Albertě.' WHERE id = 'canadian-rockies' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Malajsie', description_cs = 'Tropické pláže, panorama Kuala Lumpur a bujné džungle jihovýchodní Asie.' WHERE id = 'malaysia' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Bali', description_cs = 'Rýžové terasy, chrámové obřady, dramatické útesy a nekonečné západy slunce nad Indickým oceánem.' WHERE id = 'bali' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Yosemite', description_cs = 'Žulové útesy, obří sekvoje a dechberoucí výhledy na údolí kalifornského klenotu.' WHERE id = 'yosemite' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Silicon Valley', description_cs = 'Technologické hlavní město světa — letecké pohledy na San Jose a Bay Area.' WHERE id = 'silicon-valley' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Mexický Karibik', description_cs = 'Tyrkysové vody, starověké mayské ruiny, cenoty a bílé písečné pláže podél Riviéry Maya.' WHERE id = 'mexican-caribbean' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Yucatán', description_cs = 'Laguny s růžovými plameňáky, mayské pyramidy a barevná koloniální města hluboko v mexickém vnitrozemí.' WHERE id = 'yucatan' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Guatemala', description_cs = 'Sopky, mlhavé vysočiny, jezero Atitlán a starověké ruiny Tikalu z nebe.' WHERE id = 'guatemala' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Ekvádor', description_cs = 'Linie rovníku, andská vysočina, oblačné lesy a rozmanitost malinké, ale mocné země.' WHERE id = 'ecuador' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Kolumbie', description_cs = 'Karibské pobřeží, koloniální Cartagena, bujná kávová krajina a živá města z nebe.' WHERE id = 'colombia' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Kostarika', description_cs = 'Pura vida — deštné pralesy, sopky, divoké pobřeží a neuvěřitelná biodiverzita.' WHERE id = 'costa-rica' AND description_cs = description_en;
UPDATE destinations SET name_cs = 'Panama', description_cs = 'Kde se setkávají dva oceány — tropické ostrovy, mlhavé vysočiny a slavný průplav z nebe.' WHERE id = 'panama' AND description_cs = description_en;
