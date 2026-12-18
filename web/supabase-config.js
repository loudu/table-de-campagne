// Configuration Supabase de la version autonome.
// 1. Tableau de bord Supabase > Project Settings > API (ou bouton « Connect ») : copiez l'URL du projet
//    et la clé publique « anon » (ou « publishable »). Ne mettez JAMAIS la clé « service_role » / « secret » ici.
// 2. Mettez l'adresse e-mail du MJ dans mj (la même que dans supabase/schema.sql).
(function(){
  var url = "https://A_REMPLACER.supabase.co";
  var key = "A_REMPLACER";
  var mj = ["adresse-du-mj@exemple.fr"];
  if (key !== "A_REMPLACER") window.TDC_SUPABASE = { url: url, key: key, mj: mj };
})();
