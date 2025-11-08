# 🎛️ YaQuoiCeSoir Backoffice

Interface web pour gérer les commandes et données de production.

## 📌 Accès

```
http://yaquoicesoir.prigent.site/backoffice
https://yaquoicesoir.prigent.site/backoffice
```

## 🎯 Fonctionnalités

### Statistiques en temps réel
- 📺 Nombre de chaînes TV
- 🎬 Nombre de programmes
- 🌙 Programmes prime time
- 🖼️ Programmes avec images
- 💾 Espace disque utilisé
- ⏰ Date du dernier import

### Commandes disponibles

#### 1️⃣ **tv:update** 📺
Mettre à jour les données TV avec images
- Importe depuis XML
- Télécharge les images
- Met à jour la base de données

#### 2️⃣ **xmltv:import** 📥
Importer les données XMLTV
- Analyse le fichier XML
- Remplit la base de données

#### 3️⃣ **cache:clear** 🧹
Vider tous les caches
- Cache applicatif
- Cache configuration
- Cache routes

#### 4️⃣ **config:cache** ⚙️
Mettre en cache la configuration
- Optimise les performances
- Nécessaire après changements config

#### 5️⃣ **migrate** 🔄
Exécuter les migrations
- Crée les tables
- Applique les changements schéma

#### 6️⃣ **db:show** 🗄️
Afficher les infos base de données
- Connexion
- Caractéristiques

## 🚀 Utilisation

### Interface Web
1. Allez sur `/backoffice`
2. Consultez les statistiques
3. Cliquez sur "Lancer" pour exécuter une commande
4. Suivez la progression en temps réel
5. Les statistiques se rafraîchissent automatiquement

### Sortie des commandes
Chaque commande affiche :
- ✅ Statut (succès/erreur)
- 📋 Output complet
- ⏱️ Heure d'exécution

## 🔐 Sécurité

### Protection
- ✅ CSRF Token requis
- ✅ Whitelist de commandes
- ✅ Gestion d'erreurs

### Commandes autorisées uniquement
```php
'tv:update'
'xmltv:import'
'cache:clear'
'config:cache'
'migrate'
'db:show'
```

## 📊 Statistiques

### Affichées en temps réel
- **Chaînes TV** : Nombre total de chaînes
- **Programmes** : Tous les programmes
- **Prime Time** : Programmes 19h-23h
- **Avec Images** : Programmes avec poster
- **Espace Images** : Disque utilisé
- **Dernier Import** : Date/heure du dernier

## 🎨 Interface

Moderne et réactive :
- 📱 Responsive design
- 🎨 Gradient backgrounds
- ⚡ Actions rapides
- 📈 Statistiques live
- 🔄 Auto-refresh après action

## 🔗 Intégration API

Endpoint POST : `/backoffice/command/{command}`

```javascript
fetch('/backoffice/command/tv:update', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'X-CSRF-TOKEN': csrfToken,
    },
})
.then(r => r.json())
.then(data => console.log(data))
```

## 📝 Exemple de réponse

```json
{
    "success": true,
    "command": "tv:update",
    "output": "🚀 Starting complete TV data update...\n...",
    "time": "2025-11-08 11:37:49"
}
```

## ⚠️ Limitations

Certaines commandes peuvent prendre du temps :
- `tv:update` : 2-5 minutes
- `migrate` : 1-2 minutes
- `xmltv:import` : 1-3 minutes

Pas de timeout - attendre la fin !

## 🆘 Troubleshooting

### Commande ne répond pas
1. Vérifier les logs : `tail -f storage/logs/laravel.log`
2. Vérifier l'espace disque : `df -h`
3. Vérifier MySQL : `mysql -h localhost -u yaquoicesoir -p...`

### Erreur CSRF
- Page expiré, actualiser F5
- Clearcer caches : `cache:clear`

### Images ne téléchargent pas
- Vérifier permissions : `chmod 775 storage/app/public`
- Vérifier espace disque
- Exécuter `tv:update`
