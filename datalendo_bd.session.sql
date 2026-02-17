1 Compter le nombre de lignes dans chaque table (clients, produits, ventes, paiements)
SELECT COUNT(*) AS nombre_clients FROM clients;
SELECT COUNT(*) AS nombre_produits FROM produits;
SELECT COUNT(*) AS nombre_ventes FROM ventes ;
SELECT COUNT(*) AS nombre_paiements FROM paiements;


-- 📌 CONSIGNE 3 Écris une requête qui affiche : (column_name, data_type)
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'ventes';

-- 📌 CONSIGNE 4 Écris une requête pour afficher (La date minimum, La date maximum)
SELECT MIN(date_vente) AS date_min, MAX(date_vente) AS date_max FROM ventes;

-- 📌 CONSIGNE 5 Écris une requête qui : (Groupe par vente_id, Compte le nombre de lignes, Affiche uniquement les vente_id qui apparaissent plus d’une fois)
SELECT  id_vente, COUNT(*) AS nombre_lignes
FROM ventes
GROUP BY id_vente 
HAVING COUNT(*) > 1;

-- 📌 CONSIGNE 6 Écris une requête qui (Prend la table ventes, Fait un LEFT JOIN avec clients, Affiche les client_id de ventes qui n’existent pas dans clients)
SELECT v.id_client
FROM ventes v
LEFT JOIN clients c ON v.id_client = c.id_client
WHERE c.id_client IS NULL;

-- 📌 CONSIGNE 7 Vérifie que tous les produit_id dans ventes existent dans produits
SELECT v.id_produit 
FROM ventes v
LEFT JOIN produits p ON v.id_produit = p.id_produit
WHERE p.id_produit IS NULL;

-- 📌 CONSIGNE 8 — KPI 1 : Revenue Global
-- Calcule le chiffre d’affaires total (GMV).
SELECT SUM(montant_total) AS chiffre_affaires_total
FROM ventes ;

-- 📌 CONSIGNE 9 — KPI 2 : Nombre de transactions📌
-- Calcule le nombre total de transactions.
SELECT COUNT(DISTINCT id_vente) AS nombre_transactions
FROM ventes ;

-- 📌 CONSIGNE 10 — KPI 3 : Clients actifs
-- Calcule le nombre de clients actifs sur la période..
SELECT COUNT(DISTINCT id_client) AS nombre_clients_ayant_achete
FROM ventes ;

-- 📌 CONSIGNE 11 — KPI 4 : Panier moyen global 🔥
SELECT (ROUND(SUM(montant_total) / COUNT(DISTINCT id_vente), 2)) AS panier_moyen
FROM ventes;

-- 📌 CONSIGNE 12 Quel pays génère le plus de chiffre d’affaires ?
SELECT pays , SUM(montant_total) AS chiffre_affaires_par_pays
FROM ventes v
JOIN clients c ON v.id_client = c.id_client
GROUP BY pays 
ORDER BY chiffre_affaires_par_pays DESC;

-- 📌 CONSIGNE 13 Quelle catégorie génère le plus de chiffre d’affaires ?
SELECT p.categorie, SUM(montant_total) AS chiffre_affaires_par_categorie
FROM ventes v
JOIN produits p ON v.id_produit = p.id_produit 
GROUP BY p.categorie
ORDER BY chiffre_affaires_par_categorie DESC;

-- 📌 CONSIGNE 14 Quels sont les produits qui se vendent le plus ?
-- Et lesquels rapportent le plus ?
SELECT p.nom_produit, SUM(montant_total) AS chiffre_affaires_par_produit, sum(quantite) AS quantite_totale_vendue
FROM ventes v
JOIN produits p ON v.id_produit = p.id_produit
GROUP BY p.nom_produit 
ORDER BY chiffre_affaires_par_produit DESC
LIMIT 10;

-- 📌 CONSIGNE 15 — Dataset Client Agrégé
-- On veut créer une vue (ou requête) qui calcule pour chaque client :
SELECT c.id_client, c.nom,
COUNT(DISTINCT id_vente) AS nombre_transactions,
SUM(montant_total) AS chiffre_affaires_total, 
ROUND(SUM(montant_total) / COUNT(DISTINCT id_vente), 2) AS panier_moyen,
MIN (date_vente) AS premiere_achat,
MAX (date_vente) AS derniere_achat
FROM ventes v   
JOIN clients c ON v.id_client = c.id_client
GROUP BY c.id_client ;

-- 📌 CONSIGNE 16 — Récence Pour chaque client, calcule :
-- Nombre de jours depuis la dernière commande
SELECT id_client, (CURRENT_DATE - MAX (date_vente)) AS recence 
FROM ventes
GROUP BY id_client ;

-- 📌 CONSIGNE 17 — Fréquence Pour chaque client, calcule :
-- Nombre de transactions
 SELECT id_client, COUNT(DISTINCT id_vente) AS frequence
 FROM ventes
    GROUP BY id_client ;

-- 📌 CONSIGNE 18 — Monetary pour chaque client, calcule : Le total dépensé
SELECT id_client, SUM( montant_total) AS total_depense  
FROM ventes v
GROUP BY id_client ;

-- 📌 CONSIGNE 19 — RFM Combine les trois métriques précédentes pour chaque client avec un CTE
WITH rfm AS ( SELECT 
    v.id_client,
    (CURRENT_DATE - MAX(v.date_vente)) AS recence,
    COUNT(DISTINCT v.id_vente) AS frequence,
    SUM(v.montant_total) AS monetary
FROM ventes v
GROUP BY v.id_client ) 
SELECT * FROM rfm; 

SELECT 
    v.id_client,
    (CURRENT_DATE - MAX(v.date_vente)) AS recence,
    COUNT(DISTINCT v.id_vente) AS frequence,
    SUM(v.montant_total) AS monetary
FROM ventes v
GROUP BY v.id_client;

-- -- 📌 CONSIGNE 20 CONSIGNE 20 — Segmentation RFM
-- À partir de ton CTE rfm, tu dois ajouter une colonne : segment
WITH rfm AS ( SELECT 
    v.id_client,
    (CURRENT_DATE - MAX(v.date_vente)) AS recence,
    COUNT(DISTINCT v.id_vente) AS frequence,
    SUM(v.montant_total) AS monetary
FROM ventes v
GROUP BY v.id_client )  
SELECT *,
CASE 
    WHEN recence <= 30 AND frequence >= 5 AND monetary >= 500 THEN 'Top Client'
    WHEN recence <= 60 AND frequence >= 3 AND monetary >= 200 THEN 'Client Régulier'
    WHEN recence > 60 AND frequence < 3 THEN'Client Dormant'
    ELSE 'Client Moyen'
END AS segment
FROM rfm;