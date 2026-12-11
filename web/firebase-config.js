// Configuration Firebase de la version autonome.
// 1. Console Firebase > Paramètres du projet > Vos applications > Application Web : copiez l'objet firebaseConfig ci-dessous.
// 2. Mettez l'adresse e-mail du MJ dans mj (la même que dans firestore.rules et storage.rules).
// Ces valeurs ne sont pas secrètes : la sécurité vient des règles Firestore et Storage.
(function(){
  var config = {
    apiKey: "A_REMPLACER",
    authDomain: "A_REMPLACER.firebaseapp.com",
    projectId: "A_REMPLACER",
    storageBucket: "A_REMPLACER.firebasestorage.app",
    appId: "A_REMPLACER"
  };
  var mj = ["adresse-du-mj@exemple.fr"];
  if (config.apiKey !== "A_REMPLACER") window.TDC_FIREBASE = { config: config, mj: mj };
})();
