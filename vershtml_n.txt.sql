-- DROP FUNCTION f.vershtml_n_new(_text, text, text, bool, text, text);

CREATE OR REPLACE FUNCTION f.vershtml_n_new(_nom_vue text[], _caseacocher text DEFAULT '0'::text, _titre text DEFAULT 'Carte DGAML'::text, _clic_zoom_actif boolean DEFAULT true, _info_id text DEFAULT 'vue_defaut'::text, _rech_json text DEFAULT 'false'::text)
 RETURNS text
 LANGUAGE plpgsql
AS $function$

declare 
panel_info text := (select texte_info from infos_carte where id = _info_id);
_nbre_vues integer := array_length(_nom_vue, 1);
_nom_vues_js text := to_json(_nom_vue)::text;
dateCouranteTitre character varying := ' " - ' || to_char(current_timestamp, 'DD/MM/YYYY') || ' " ';
dateCouranteMinute character varying := ' " - ' || to_char(current_timestamp, 'DD/MM/YYYY HH24:MI') || ' " ';

partieDébut character varying :=  
'<!DOCTYPE html>
<html>    
  <head>
  
	<link rel="stylesheet" href="/Ressources/API_JS/modern UI/leaflet.css" />
	<script src="/Ressources/API_JS/librairies_cd30/leaflet.js"></script>

	<!-- <link rel="stylesheet" href="/Ressources/API_JS/modern UI/modern-ui-si3p0.css" /> -->
	<!-- <script src="/Ressources/API_JS/modern UI/modern-dock.js"></script>	 -->
	
	<link rel="stylesheet" href="./nouvelle-ui-claude.css" />
	<script src="./modern-dock-claude.js"></script>	
	
	<title id="ti">Carte Leaflet</title>
	<meta http-equiv="Content-Type" content="text/html;charset=UTF-8" />
	<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
	
	<!-- limite geojson du Gard -->
	<script src="/Ressources/API_JS/librairies_cd30/gard.js"></script>

	<!-- création boutons - lib. fontawesome icones pr boutons -->
	<script type="text/javascript" src="/Ressources/API_JS/easy-button.js"></script>
	<link rel="stylesheet" href = "/Ressources/API_JS/easy-button.css" />	 
	<link rel="stylesheet" href="/Ressources/API_JS/images/easyButton/fontawesome-free-6.6/css/all.min.css" />

	<!-- Widget vigilance météo -->
	<link rel="stylesheet" href="/Ressources/API_JS/modern UI/widget-meteo.css">
	<!-- force recharge cache du js -->
	<script>document.write(''<script src="/Ressources/API_JS/modern UI/widget-meteo-api.js?v='' + Date.now() + ''"><\/script>'');</script> 
	<!-- <script src="/Ressources/API_JS/modern UI/widget-meteo-api.js"></script> -->

	<!-- Impression carte -->
	<script src="/Ressources/API_JS/modern UI/leaflet.browser.print.js"></script>

	<!-- Panneau texte Aide et Info -->
	<script src="/Ressources/API_JS/Leaflet.Dialog.js"></script>
  	<link rel="stylesheet" href="/Ressources/API_JS/modern UI/Leaflet.Dialog.css" /> 

	<!-- Permalink pr centrage dyn graflex -->
	<script src="/Ressources/API_JS/leaflet.permalink.js"></script>

	<!-- mesure distance -->
	<link rel="stylesheet" type="text/css" href="/Ressources/API_JS/leaflet-ruler.css">
	<script src="/Ressources/API_JS/leaflet-ruler.js"></script>

	<!-- acces streetview, panoramax... -->
	<script src="/Ressources/API_JS/modern UI/streetview.js"></script>
	
	<!-- bloc legende dyn -->
	<script type="text/javascript" src="/Ressources/API_JS/modern UI/leaflet.legend.js"></script>	
	<link rel="stylesheet" href="/Ressources/API_JS/modern UI/leaflet.legend.css" />

	<!-- rech Json -->
	<link rel="stylesheet" href="/Ressources/API_JS/leaflet-search.css"/>
	<script src="/Ressources/API_JS/leaflet-search.js"></script>

	<!-- clic droit coord GPS -->
	<script src="/Ressources/API_JS/leaflet.contextmenu.js"></script> 

	<!-- IGN rech. lieux et calcul isochrones -->
	<script src="/Ressources/API_JS/GpPluginLeaflet.js"></script> 
	<link rel="stylesheet" href="/Ressources/API_JS/GpPluginLeaflet.css"/>	

	<!-- Import fichiers Geo -->
	<script src="/Ressources/API_JS/betterFileLayer.js"></script> 
	<link rel="stylesheet" href="/Ressources/API_JS/betterFileLayer.css"/>	

	<!-- Rech par coord -->
	<link rel="stylesheet" href="/Ressources/API_JS/modern UI/geosearch.css"/>
	<script src="/Ressources/API_JS/modern UI/geosearch.js"></script>

	<!-- Effet 3D sur batis -->
	<script type="text/javascript" src="/Ressources/API_JS/OSMBuildings-leaflet.js"></script>	
	<script src="/Ressources/API_JS/modern UI/visuBati3D.js"></script>
	
	<!-- spiderfy points superposés -->
	<script src="/Ressources/API_JS/overlap-marker.js"></script>

	<!-- MapTiler sdk fonds vecteurs -->
	<script src="/Ressources/API_JS/modern UI/maptiler/maptiler-sdk.min.js"></script>
    <link href="/Ressources/API_JS/modern UI/maptiler/maptiler-sdk.css" rel="stylesheet" />
    <script src="/Ressources/API_JS/modern UI/maptiler/maptilersdk-leaflet.js"></script>
	
	</head>
	
	<!-- blocs sidebar repliables -->
	<style>
		.modern-family-title { cursor: pointer; }
		.modern-family-chevron { display: inline-flex; }
		.modern-family[data-expanded="false"] > :not(.modern-family-title) { display: none; }
		.modern-family-fonds-plan .modern-family-title:hover { background: #ddedf9; transition: background .18s ease; }
		.modern-family-tools .modern-family-title:hover { background: #e8f6f2; transition: background .18s ease; }
		.modern-family-tools { background: #fff; transition: background .18s ease; }
		.modern-family-tools[data-expanded="false"] { background: #e8f6f2; }
		.modern-family-tools[data-expanded="false"] .modern-family-title:hover { background: #d4efe6;}
	</style>
	<script>
		// Ouvre / ferme le bloc dont on clique le titre 
		document.addEventListener("click", function (e) {
			var titre = e.target.closest(".modern-family-title");
			if (!titre) return;
			var section = titre.closest(".modern-family");
			if (section) section.dataset.expanded = (section.dataset.expanded === "false") ? "true" : "false";
		});
	</script>
	
  <body onload="main()">
  <div class="modern-carte-shell">
    <header class="modern-header">
      <div id="modernLogosDock" class="modern-logos-dock modern-header-logos" aria-label="Liens rapides"></div>
      <div class="modern-header-titles">
        <h1>Surveillance du réseau - source CD30 - Waze</h1>
      </div>
      <div class="meteo-zone">
        <div id="meteoWidget" class="modern-meteo-widget"></div>
      </div>
      <div class="modern-header-actions">
        <div id="modernHeaderInfoDock" class="modern-header-help modern-header-info"></div>
        <div id="modernHeaderHelpDock" class="modern-header-help modern-header-aide"></div>
      </div>
    </header>
    <div class="modern-main-content">
      <aside class="modern-sidebar" aria-label="Panneau de pilotage cartographique">
	    <section class="modern-family modern-family-fonds-plan" data-expanded="true" data-fonds-affichage="pastilles">
          <div class="modern-family-title"><span>Fonds de plan</span><em>couches</em><span class="modern-family-chevron"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg></span></div>
        </section>
        <section class="modern-family modern-family-metier" data-expanded="true">
          <div class="modern-family-title"><span>Données métier</span><em></em><span class="modern-family-chevron"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg></span></div>
        </section>
        <section class="modern-family modern-family-tools" id="modernToolsSection" data-expanded="true">
          <div class="modern-family-title"><span>Outils carte</span><em id="modernToolsCount">plugins</em><span class="modern-family-chevron"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg></span></div>
          <div id="modernToolsDock" class="modern-tools-dock" aria-label="Outils de la carte"></div>
        </section>
      </aside>
      <div class="modern-sidebar-resizer" tabindex="0" role="separator" aria-label="Redimensionner le panneau"></div>
      <main class="modern-map-area"><div id="carteId"></div></main>
    </div>
  </div>
</body>

</html>
 
<script>

	valeurTitre1 = "' || _titre || '";
	const textarea = document.createElement("textarea");
	textarea.innerHTML = valeurTitre1;
	valeurTitre1 = textarea.value;
	nbreDeVues = ' ||_nbre_vues|| ';
	nomVues = ' || _nom_vues_js || ';
	strRechJson = "' || _rech_json || '";
	clicZoomActif = ' || _clic_zoom_actif || ';	

	nomVues = nomVues.map(vue => {
	    vue = vue.replace(/_4map$/i, "").replace(/_/g, " ");
	    return vue.charAt(0).toUpperCase() + vue.slice(1);
	});
	
	var vuesEtiquetteRD = ["d30 3vitinerairetype filtre","voies vertes","d30 3vitinerairetype","d30 troncon ref 3v sdm","d30 troncon ref 3v cd30","d30 troncon ref 3v autre cd30","srt segment vv",
	"reseauroutier","reseauroutier sanslegende","lineaire","utvi troncon","utva troncon","utal troncon","utbe troncon","utba troncon","d30 troncon","PERMLimitationVitesse"];
	var vueCouranteEtiquetteRD = false;
	var vueCouranteTroncon = false;
	// vues dont les lignes gardent leur infobulle
	var vuesInfobulleGardee = ["utvi troncon","utva troncon","utal troncon","utbe troncon","utba troncon","d30 troncon","d30 3vitinerairetype filtre","voies vertes","d30 3vitinerairetype","d30 troncon ref 3v sdm","d30 troncon ref 3v CD30","d30 troncon ref 3v autre CD30","srt segment vv"];
	var vueCouranteInfobulle = false;
	// couches polygones (nom de couche de la sidebar) affichees au-dessus des lignes a leur activation, au lieu d etre repoussees au fond
	var couchesPolygoneDessus = ["Plante invasive sur accotement"];
	function estCouchePolygoneDessus(nomCouche) {
		return couchesPolygoneDessus.some(function(nom) { return normaliserNomVue(nom) === normaliserNomVue(nomCouche); });
	}
	
	L.Icon.Default.imagePath = ''/Ressources/API_JS/images/'';

	function ajusterLargeurColonnesLegende(racineLegende) {
	    var base = racineLegende || maCarte.getContainer();
	    var container = base.querySelector(''.leaflet-legend-contents.deux-colonnes'');
	    if (!container) return;
	
	    // Largeur réelle du libellé le plus long
	    var spans = container.querySelectorAll(''.leaflet-legend-item span'');
	    var largeurMaxLib = 0;
	    spans.forEach(function(span) {
	        if (span.offsetWidth > largeurMaxLib) largeurMaxLib = span.offsetWidth;
	    });
	
	    // Largeur colonne = libellé + icône/picto + petite marge de sécurité
	    var largeurColonne = largeurMaxLib + 30;
	
	    container.querySelectorAll(''.leaflet-legend-column'').forEach(function(col) {
	        col.style.minWidth = largeurColonne + ''px'';
	    });
	}	
	
	var tabNettoyé = [];

	if (valeurTitre1.endsWith("3D")) {
			nbreDeVues = nbreDeVues - 1;
		}

	if (valeurTitre1 == "Surveillance du réseau - source CD30 - Waze"){
		setTimeout(function() {window.location.reload()}, 600000);
	}

tabCoucheMetier = []; 

';

partieCodeJS character varying :=    
'  

// Vérifier si la couche a au moins une feature avec coordonnées
tabCoucheMetier = tabCoucheMetier.map(function(couche, index) {
    var donnees = Array.isArray(couche) ? couche[0] : couche;
    
    // Fonction locale : vérifie qu''une feature a une géométrie réellement exploitable
    function geometrieUtile(feature) {
        if (!feature.geometry) return false;
        var coords = feature.geometry.coordinates;
        if (!Array.isArray(coords) || coords.length === 0) return false;
        
        // Extraction récursive de tous les points [lng, lat]
        function extrairePoints(arr) {
            if (!Array.isArray(arr) || arr.length === 0) return [];
            if (typeof arr[0] === ''number'') return [arr];
            return arr.reduce(function(acc, sub) {
                return acc.concat(extrairePoints(sub));
            }, []);
        }
        
        var points = extrairePoints(coords);
        if (points.length === 0) return false;
        if (feature.geometry.type === ''Point'') return points.length === 1;
		if (feature.geometry.type === "MultiPoint") {
			return Array.isArray(feature.geometry.coordinates[0]) &&
			feature.geometry.coordinates[0].length >= 2;
		}
        if (points.length < 2) return false;
        
        // Au moins un point doit différer du premier
        var premier = points[0];
        return points.some(function(p) {
            return p[0] !== premier[0] || p[1] !== premier[1];
        });
    }
    
    var estValide = donnees && 
                    donnees.features && 
                    donnees.features.length > 0 &&
                    donnees.features.some(geometrieUtile);
    
    if (estValide) {
        // afficher couches avec une partie de coord nulles aussi
        donnees.features = donnees.features.filter(geometrieUtile);
        return couche; 
    } 	
   // Renommer en "couche x vide" et coord point bidon pour ne pas planter carte
    else {
        return [{
            "type": "FeatureCollection", 
            "features": [{
                "type": "Feature", 
                "geometry": {"type": "Point", "coordinates": [14, 43]}, 
                "properties": {
                    "Couche": "Couche vide", 	
					"nomcouche": `<span style="color:#9a3108;">${nomVues[index]} vide</span>`					
                }
            }]
        }];
    }
});
nbreDeVues = tabCoucheMetier.length;

// Regrouper les éléments d`un tableau dans un objet en fonction de la valeur d`un de leurs attributs
function groupBy(tableauDonnees, cheminPropriete) {
    // reduce() parcourt le tableau et construit l''objet final regroupé
    return tableauDonnees.reduce((groupesCrees, elementCourant) => {        
        // On navigue dans l''élément (ex: "properties.nature") pour trouver le nom du groupe
        const valeurDuGroupe = cheminPropriete.split(''.'').reduce((objetCourant, sousPropriete) => objetCourant?.[sousPropriete], elementCourant);        
        // Si le groupe n''existe pas encore, on l''initialise avec un tableau vide [], puis on y ajoute l''élément
        (groupesCrees[valeurDuGroupe] = groupesCrees[valeurDuGroupe] || []).push(elementCourant);        
        // On retourne l''objet enrichi pour le passage au prochain élément
        return groupesCrees;        
    }, {}); // {} = objet vide de départ
}

// Inverser les coordonnées des géométries. GeoJSON impose [Longitude, Latitude] mais Leaflet lit les coordonnées au format [Latitude, Longitude] (api turf)
function flipGeoJSON(coords) {
    if (typeof coords[0] === ''number'') {
        return [coords[1], coords[0]];
    }
    return coords.map(elementTableau => flipGeoJSON(elementTableau));
}

// gestion survol + clic des boutons (service visu, recherche)
function ajouterHoverEtClic(bouton, params) {
    let isLocked = false;
    const {
        isVisible, 
        afficher,  
        masquer, 
        onClose
    } = params;

    if (bouton) {
        bouton.addEventListener(''click'', () => {
            isLocked = !isLocked;
            if (!isVisible()) {
                afficher();
            }
        });

        bouton.addEventListener(''mouseenter'', () => {
            if (!isLocked && !isVisible()) {
                afficher();
            }
        });

        bouton.addEventListener(''mouseleave'', () => {
            if (!isLocked && isVisible()) {
                masquer();
                isLocked = false;
            }
        });

        if (onClose) {
            onClose(() => {
                isLocked = false;
            });
        }
    }
}

// Export CSV multi-entités utilisé par popups multi-lignes et import fichiers
window.exportTronconCSV = function(dataGroupEncoded, nomFichier) {
    var dataArray = JSON.parse(decodeURIComponent(dataGroupEncoded));

    // Récupérer TOUTES les colonnes uniques de toutes les entités, nomcouche en col 1
    var toutesColonnes = [''nomcouche''];
    dataArray.forEach(function(item) {
        Object.keys(item).forEach(function(k) {
            if (!toutesColonnes.includes(k) && !k.match(/^([Cc]ouleur|[Ll]egende|[Ii]cone|ordre_legende|dash|to_timestamp|afficherlegouverture|leafletsearch)$/)) {
                toutesColonnes.push(k);
            }
        });
    });

    // Construction du CSV (BOM UTF-8 pour Excel)
    var csv = "\uFEFF" + toutesColonnes.join(";") + "\r\n";

    dataArray.forEach(function(item) {
        var ligne = toutesColonnes.map(function(col) {
            var val = item[col] === null || item[col] === undefined ? "" : String(item[col]);
            return ''"'' + val.replace(/<[^>]*>/g, "").replace(/"/g, ''""'') + ''"'';

        });
        csv += ligne.join(";") + "\r\n";
    });

    var col1 = dataArray[0][toutesColonnes[0]] || "export";
    var col2 = dataArray[0][toutesColonnes[1]] || "";
    var col10 = dataArray[0][toutesColonnes[9]] || "";
    var nomFichierFinal = [col1, col2, col10].filter(Boolean).join("_").replace(/[\/\\:*?"<>|]/g, ''_'');
    var blob = new Blob([csv], { type: ''text/csv;charset=utf-8;'' });
    var link = document.createElement("a");
    link.href = URL.createObjectURL(blob);
    link.download = nomFichierFinal + ".csv";
    link.click();
};

// En-tête de popup : nom de la couche + icône (ou pastille de couleur)
function construireEntetePopup(pps, nomForce) {
    var nom = nomForce || (pps && (pps.nomcouche || pps.legende)) || "";
    if (!nom) return "";
    var visuel = "";
    if (pps && pps.icone) {
        visuel = "<img class=''popup-entete-icone'' src=''" + pps.icone + "'' alt='''' />";
    } else if (pps && pps.couleur && pps.couleur !== "Non défini") {
        visuel = "<span class=''popup-entete-pastille'' style=''background:" + pps.couleur + "''></span>";
    }
    return "<div class=''popup-entete''>" + visuel +
           "<span class=''popup-entete-titre''>" + nom + "</span></div>";
}

// Formate une ligne de champ : libellé (gras sombre) + valeur (atténuée)
function formaterChampPopup(label, valeurHtml) {
    var vide = (valeurHtml === "" || valeurHtml == null);
    // Valeur = URL brute → lien compact au lieu de l''URL entière
    if (!vide && /^https?:\/\//i.test(String(valeurHtml))) {
        valeurHtml = "<a href=''" + valeurHtml + "'' target=''_blank'' rel=''noopener''>Accéder au lien</a>";
    }
    var cle = "<span class=''popup-cle''>" + label + (vide ? "" : ":") + "</span>";
    return vide ? cle : cle + " <span class=''popup-val''>" + valeurHtml + "</span>";
}

// Étiquettes RD du Réseau routier 
function propTrim(props, nom) {
    for (var cle in props) {
        if (cle.trim() === nom) return (props[cle] || "").toString().trim();
    }
    return "";
}
// normalisation nom de vue (sans accents ni casse) pour ciblage étiquettes RD 
function normaliserNomVue(s) {
    return (s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/\s+/g, " ").trim();
}
console.log("nom Vues normalisées : ", nomVues.map(normaliserNomVue));

var groupeEtiquettesRD = null;
function gererEtiquettesRD(map) {
    if (!map) return;
    // Pane dédié (z-index 450) : au-dessus des lignes (overlayPane 400), sous les marqueurs (600).
    if (!map.getPane("etiquettesRD")) {
        map.createPane("etiquettesRD");
        map.getPane("etiquettesRD").style.zIndex = 450;
    }
    if (!groupeEtiquettesRD) groupeEtiquettesRD = L.layerGroup().addTo(map);

    function rafraichirEtiquettesRD() {
        groupeEtiquettesRD.clearLayers();
        var limites = map.getBounds();
        var centre = map.getCenter();
        var parRD = {}; 
        map.eachLayer(function (couche) {
            if (!(couche instanceof L.Polyline)) return;
            if (!couche.options || !couche.options.rdLabel) return;
            if (couche.options.rdProximite && map.getZoom() <= 11.5) return;
            var points = [];
            (function aplatir(arr) {
                for (var i = 0; i < arr.length; i++) {
                    if (Array.isArray(arr[i])) aplatir(arr[i]);
                    else points.push(arr[i]);
                }
            })(couche.getLatLngs());
            var visibles = points.filter(function (p) { return limites.contains(p); });
            if (!visibles.length) return;
            var longTotale = 0;
            for (var j = 1; j < visibles.length; j++) {
                longTotale += visibles[j - 1].distanceTo(visibles[j]);
            }
            var cible = longTotale / 2, parcouru = 0, meilleur = visibles[0];
            for (var k = 1; k < visibles.length; k++) {
                parcouru += visibles[k - 1].distanceTo(visibles[k]);
                if (parcouru >= cible) { meilleur = visibles[k]; break; }
            }
            var dist = centre.distanceTo(meilleur);
            var rd = couche.options.rdLabel;
            if (!parRD[rd] || dist < parRD[rd].dist) {
                parRD[rd] = { point: meilleur, dist: dist, color: couche.options.rdColor || couche.options.rdLabelColor || couche.options.color || "#888" };
            }
        });
        // Pose une seule étiquette par numéro RD
        Object.keys(parRD).forEach(function(rd) {
            var info = parRD[rd];
            L.marker(info.point, {
                icon: L.divIcon({
                    className: "label-route-rd-wrap",
                    html: "<span class=\"label-route-rd\" style=\"border-color:" + info.color + "\">" + rd + "</span>",
                    iconSize: [0, 0]
                }),
                pane: "etiquettesRD",
                interactive: false,
                keyboard: false
            }).addTo(groupeEtiquettesRD);
        });
    }

    // Repositionne au pan/zoom ; (ré)affiche au (dé)cochage. Debounce des rafales layeradd.
    var timerEtiquettesRD = null;
    function planifierEtiquettesRD() {
        clearTimeout(timerEtiquettesRD);
        timerEtiquettesRD = setTimeout(rafraichirEtiquettesRD, 80);
    }
    map.on("moveend zoomend", planifierEtiquettesRD);
    map.on("layeradd layerremove", function (e) {
        if (e.layer instanceof L.Polyline && e.layer.options && e.layer.options.rdLabel) {
            planifierEtiquettesRD();
        }
    });
    rafraichirEtiquettesRD();
}

function CarteLeaflet(conteneurId) {
	// Conserve et réutilise les fonds MapTiler au lieu de détruire leur moteur WebGL.
	// Évite les erreurs console lors des changements de fond, notamment vers CartoDB.
	(function (p) {
    const add = p.onAdd;

    p.onAdd = function (map) {
        if (!this._maptilerMap) return add.call(this, map);

        const pane = map.getPane(this.getPaneName());
        if (!this._container.parentNode) pane.appendChild(this._container);

        this._offset = map.containerPointToLayerPoint([0, 0]);

        if (map.options.zoomAnimation && map._proxy)
            L.DomEvent.on(map._proxy, L.DomUtil.TRANSITION_END,
                          this._transitionEnd, this);

        this._maptilerMap.resize();
        this._update();
    };

    p.onRemove = function (map) {
        if (map._proxy)
            L.DomEvent.off(map._proxy, L.DomUtil.TRANSITION_END,
                           this._transitionEnd, this);

        this._container.remove();
    };

    const transition = p._transitionEnd;

    p._transitionEnd = function () {
        if (!this._map || !this._maptilerMap) return;

        L.Util.requestAnimFrame(function () {
            if (this._map && this._maptilerMap)
                transition.call(this);
        }, this);
    };
	})(L.maptiler.MaptilerLayer.prototype);

	var orthoIGN = L.tileLayer(
		"https://data.geopf.fr/tms/1.0.0/ORTHOIMAGERY.ORTHOPHOTOS/{z}/{x}/{y}.jpeg",
		{
			maxZoom: 21,
			maxNativeZoom: 18,
			attribution: ''&copy; <a href="https://cartes.gouv.fr/" target="_blank">IGN</a>''
		}
	);
	var orthoIGNAvecBDTopo = L.tileLayer(
		"https://data.geopf.fr/tms/1.0.0/ORTHOIMAGERY.ORTHOPHOTOS/{z}/{x}/{y}.jpeg",
		{
			maxZoom: 21,
			maxNativeZoom: 18,
			attribution:
				''&copy; <a href="https://cartes.gouv.fr/" target="_blank">IGN</a>''
		}
	);

	const coucheBDTopo = "TRANSPORTNETWORKS.ROADS";
	const BDTopo = L.tileLayer (
		"https://data.geopf.fr/wmts?SERVICE=WMTS" +
		"&REQUEST=GetTile&VERSION=1.0.0" +
		"&LAYER=" + coucheBDTopo +
		"&STYLE=normal&TILEMATRIXSET=PM" +
		"&TILEMATRIX={z}&TILEROW={y}&TILECOL={x}" +
		"&FORMAT=image/png",
		{
			maxZoom: 20,
			maxNativeZoom: 18
		}
	);

	// fonds superposés
	var groupeOrthoRoad = L.layerGroup([
		orthoIGNAvecBDTopo,
		BDTopo
	]);
		
	var cartoDB = L.tileLayer(
		"https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png?key=cb1_2a4r_1_6950b1604182c04f83c08c85"
		,{
			subdomains: ''abcd'',maxZoom: 22,maxNativeZoom: 20
		}
	);

	// fonds IGN tuiles vecteurs
	var mapTilerEpure = L.maptiler.maptilerLayer({
	  style: "http://si3p0/ressources/API_JS/modern UI/maptiler/epure.json",
	  apiKey: "DgI4UR0ibw23tlux6WWD",
	  attribution:''&copy; <a href="https://cartes.gouv.fr" target="_blank">IGN</a>''
	});	
		
	var MapTilerNoiretBlanc = L.maptiler.maptilerLayer({
	  style: "http://si3p0/ressources/API_JS/modern UI/maptiler/gris.json",
	  apiKey: "DgI4UR0ibw23tlux6WWD",
	  attribution: ''&copy; <a href="https://cartes.gouv.fr" target="_blank">IGN</a>''
	});	

	var MapTilerStandard = L.maptiler.maptilerLayer({
	  style: "http://si3p0/ressources/API_JS/modern UI/maptiler/standard.json",
	  apiKey: "DgI4UR0ibw23tlux6WWD",
	  attribution: ''&copy; <a href="https://cartes.gouv.fr" target="_blank">IGN</a>''
	});

	var tabGeomCouche = [];	
	tabComposantLeg = [];
	tabEltsMarkerLeg = [], tabEltsMLSLeg = [], tabEltsMPLeg = [];	
	var presenceLegende = false, presenceIcone = false;
	var markersOmsCouche = [];	
	var indexSpatial = {};
	
	this.ajoutCoucheGeojson = function () {

		// stockage des lignes de memes coord 
		var indexSpatial = {};
		tabCoucheMetier.forEach(function(c) {
			// verif existence features
			if (c[0] && c[0].features) {
				c[0].features.forEach(function(f) {
					if (f.geometry.type === "MultiLineString") {
						var cle = JSON.stringify(f.geometry.coordinates);
						if (!indexSpatial[cle]) {
							indexSpatial[cle] = [];
						}
						indexSpatial[cle].push(f);
					}
				});
			}
		});		
	
	function styleCoucheMétier(élément) {	 
		if (élément.properties.couleur){		
			var couleurEltCouche = élément.properties.couleur;  
			}
		else {
			var couleurEltCouche = "red";	
			}
		if (élément.geometry.type == "MultiPolygon") {
			var styleCouchePolygon = {	
				color: couleurEltCouche
				//fillOpacity: 0.1
			};
			return styleCouchePolygon;
		}
		
		if (élément.geometry.type == "MultiLineString") {
			var styleCoucheMLS = {	
				color: couleurEltCouche
			}
			if (élément.properties.dash === true) {
				styleCoucheMLS.dashArray = ''5,10'';
			}	
			return styleCoucheMLS;
		}
		
	}

	function traiterEltsCouche (élément, couche) {		
		// polygone d une couche de couchesPolygoneDessus : non repousse au fond
		if (couche instanceof L.Polygon) couche.polygoneDessus = estCouchePolygoneDessus(élément.properties.nomcouche);
		if (vueCouranteEtiquetteRD && couche instanceof L.Polyline && !(couche instanceof L.Polygon)) {
			couche.options.rdLabel = (élément.properties["RD "] || élément.properties["RD"] || propTrim(élément.properties, "Numero")).toString().trim();
			couche.options.rdLabelColor = élément.properties.couleur || couche.options.color || "#888";
			var niveauRDet = propTrim(élément.properties, "Niveau") || (élément.properties["legende"] || "").toString();
			couche.options.rdProximite = /proximit/i.test(niveauRDet);
		}
		
		function nettoyerValNulles() {
			for (var nomPpté in élément.properties) {	
				if (élément.properties[nomPpté] == null) {
					élément.properties[nomPpté] = "Non défini";}	
			}
		}

		function formaterLienHttp(){
			for (var nomPpté in élément.properties) {
				if (nomPpté.match(/[Ll]ien/) && élément.properties[nomPpté] !== "Non défini") {
					élément.properties[nomPpté] = "<a href=" + élément.properties[nomPpté].replace(/ /g,"%20") + " title="+ élément.properties[nomPpté].replace(/ /g,"%20") + " target=_blank> " + "Accéder au lien</a>";	
				}
				else if (nomPpté.match(/[Ee]mail|[Mm]ail/) && élément.properties[nomPpté] !== "Non défini") {
					élément.properties[nomPpté] = "<a href=mailto:" + élément.properties[nomPpté] + " target=_blank> " + élément.properties[nomPpté] + " </a>";
				}
			}	
		}
		

	function surlignerElt() { 
		flagHoverSurlignage = false; 
		
	    var couleurEltCouche = élément.properties.couleur || "red";
	    var typeGeometryG = élément.geometry.type;
	
	    if (typeGeometryG.includes("LineString")) {
	        couche._estSélectionné = false;
	
	        // On attache les événements à la couche
	        couche.on({
	            click: function(e) {
	                e.target._estSélectionné = true;
	                e.target.setStyle({
	                    color: "#ff6600",
	                    weight: 10,
	                    opacity: 0.5
	                });
	            },
	            popupclose: function(e) {
	                e.target._estSélectionné = false;
	                e.target.setStyle({							
	                    color: couleurEltCouche,
	                    weight: 3,
	                    opacity: 1
	                });
	            },
	            mouseover: function(e) {
	                if (flagHoverSurlignage && !e.target._estSélectionné) {
	                    e.target.setStyle({
	                        weight: 6,
	                        color: ''red'',
	                        opacity: 0.6
	                    });
	                }
	            },
	            mouseout: function(e) {
	                if (flagHoverSurlignage && !e.target._estSélectionné) {
	                    e.target.setStyle({							
	                        color: couleurEltCouche,
	                        weight: 3,
	                        opacity: 1
	                    });
	                }
	            }
	        });
	    }
			// surlignage polygones
			function créerSurlignage () {
				couche.setStyle({
					color: "#ff6600",
					weight: 10,
					opacity: 0.5
				});
			}
			function resetSurlignage () {
				if (élément.properties.couleur){		
					var couleurEltCouche = élément.properties.couleur;  
				}
				else {
					var couleurEltCouche = "red";	
				}
				couche.setStyle({							
					color: couleurEltCouche,
					weight: 3,
					opacity: 1
				});
			}						
			typeGeometryG = élément.geometry.type;	
			if (typeGeometryG.includes("Polygon")) {
				couche.on({
					click: créerSurlignage,	
					popupclose: resetSurlignage
				});	
			}
	}
			
		function creerTabLegende() {
			if ((élément.properties.couleur == "Non défini" || typeof élément.properties.couleur === "undefined") && (élément.geometry.type !== "Point" && élément.geometry.type !== "MultiPoint")){
				élément.properties.couleur = "red";
			}	
			if (élément.properties.legende){					
				presenceLegende = true;
				tabComposantLeg.push([élément.geometry.type, élément.properties.legende, élément.properties.couleur, élément.properties.icone, 
				élément.properties.afficherlegouverture, élément.properties.nomcouche, élément.properties.ordre_legende]);
			}
			tabGeomCouche.push([élément.geometry.type, élément.properties.nomcouche]);	
		}
		
	function creerPopupEtLegende() {
    // aggregation popups doublons
    var propsGroupes = [élément.properties];
    if (élément.geometry.type === "MultiLineString") {
        var geoRef = JSON.stringify(élément.geometry.coordinates);
        if (indexSpatial[geoRef]) {
            propsGroupes = indexSpatial[geoRef].map(function(f) { return f.properties; });
        }
    }

    var estMulti = propsGroupes.length > 1;
    var contenuFinalPopup, texteTooltip;
    if (estMulti) {
        var htmlParts = [];
        propsGroupes.forEach(function(pps, idx) {
            var p = [];
            var nom = pps.nomcouche || pps.legende || ("Entité " + (idx + 1));
            
            p.push(construireEntetePopup(pps, nom));
            p.push("<div style=''padding:5px;''>");
            var details = [];
            for (var nomPpté in pps) {
                if (!nomPpté.match(/^([Cc]ouleur|[Ll]egende|[Ii]cone|to_timestamp|dash|nomcouche|ordre_legende|afficherlegouverture|leafletsearch)$/)) {
                    var ligne = formaterChampPopup(nomPpté, pps[nomPpté]);
                    nomPpté.match(/^([Nn]uméro [Rr]oute|[Nn]umeroroute|[Rr][Dd])$/) ? details.unshift(ligne) : details.push(ligne);
                }
            }
            p.push(details.join("<br />"));
            p.push("</div>");
            htmlParts.push(p.join(""));
        });

        // AJOUT DU BOUTON UNIQUE EN FIN DE POPUP 
        var dataGroupJSON = encodeURIComponent(JSON.stringify(propsGroupes));
        var boutonExport = "<div style=''text-align:center; padding:10px; border-top:1px solid #ddd;''>" +
                           "<button onclick=''window.exportTronconCSV(\"" + dataGroupJSON + "\", \"Export\")'' class=''btn-export-csv''>" +
                           "<i class=''fa fa-file-excel-o''></i> Exporter les " + propsGroupes.length + " entités (CSV)</button>" +
                           "</div>";

        contenuFinalPopup = "<div class=''popup-scroll grille-active''>" + htmlParts.join("<hr class=''sep-grille'' />") + "</div>" + boutonExport;
        texteTooltip = "<b>" + propsGroupes.length + " lignes superposées</b><br/><i>Cliquez pour le détail</i>";

	} else {
    // CAS STANDARD (Sans doublon) 
    var tableauContenuPopup = [], tableauContenuTooltip = [];
    var pps = élément.properties;
    for (var nomPpté in pps) {
        if (nomPpté.match(/^([Nn]uméro [Rr]oute|[Nn]umeroroute|[Rr][Dd])$/)) {
            tableauContenuPopup.unshift(formaterChampPopup(nomPpté, pps[nomPpté]));
        } else {
            if (!nomPpté.match(/^([Cc]ouleur|[Ll]egende|[Ii]cone|to_timestamp|dash|nomcouche|ordre_legende|afficherlegouverture|leafletsearch)$/)) {
                tableauContenuPopup.push(formaterChampPopup(nomPpté, pps[nomPpté]));
            }
            if (!nomPpté.match(/^([Cc]ouleur|[Ll]egende|[Ll]ien|[Ii]cone|to_timestamp|dash|nomcouche|ordre_legende|afficherlegouverture|leafletsearch)/)) {
                tableauContenuTooltip.push("<b>"+ nomPpté + ":</b> " + pps[nomPpté]);
            }
        }
    }
    contenuFinalPopup = construireEntetePopup(élément.properties) + tableauContenuPopup.join("<br />");
    texteTooltip = tableauContenuTooltip.join("<br />");
	}

	// APPLICATION À TOUS LES OBJETS 
		var optionsPopup = { 
			maxWidth: estMulti ? 650 : 400, 
			minWidth: estMulti ? 250 : 125,
			closeOnClick: !estMulti,
			// decalage en haut a droite pour ne pas masquer ligne
			offset: estMulti ? [200, -40] : [0, 0]
			};
		var optionsTooltip = { sticky: true, opacity: 0.9 };

		// Application sur la couche principale (GeoJSON)
		couche.bindPopup(contenuFinalPopup, optionsPopup);
		// Tooltip allégé sur polygones 2 premières propriétés
		if (élément.geometry.type === "MultiPolygon" || élément.geometry.type === "Polygon") {
			var tooltipCourt = tableauContenuTooltip.slice(0, 2).join("<br />");
			couche.bindTooltip(tooltipCourt, { sticky: true, opacity: 0.9, className: ''tooltip-polygone'' });
		} else if (élément.geometry.type === "LineString" || élément.geometry.type === "MultiLineString") {
			// pas de tooltip ligne sur les vues RD 
			if (!vueCouranteEtiquetteRD || vueCouranteTroncon || vueCouranteInfobulle) { couche.bindTooltip(texteTooltip, optionsTooltip); }
		} else {
			couche.bindTooltip(texteTooltip, optionsTooltip);
		}

		// Application sur les Markers (Légende)
		if (élément.properties.icone && élément.properties.legende && (élément.geometry.type == "Point" || élément.geometry.type == "MultiPoint")){
			var iconeMarker = L.icon({iconUrl: élément.properties.icone, iconSize: [38,38], iconAnchor: [19,39], popupAnchor: [-1,-39]});
			var élémentsPoint = L.marker(élément.geometry.coordinates.slice().reverse(), {icon: iconeMarker, cleUniqueLegende: élément.properties.legende + "_" + élément.properties.icone});    
			tabEltsMarkerLeg.push(élémentsPoint);
			élémentsPoint.bindPopup(contenuFinalPopup, optionsPopup).bindTooltip(texteTooltip, optionsTooltip);
		}

	// Application sur les MultiLineString (Légende)
	if (élément.properties.couleur && élément.properties.legende && élément.geometry.type == "MultiLineString"){
	// Remplacement de librairie turf par fonction native flipGeoJSON
    var coordsMLS = flipGeoJSON(élément.geometry.coordinates);
    var couleurOrigine = élément.properties.couleur;

    var styleMLS = { 
        color: couleurOrigine, 
        weight: 3, 
        opacity: 1,
    	nomCoucheMLSEtCouleur: élément.properties.nomcouche.concat(élément.properties.couleur).concat("||").concat(élément.properties.legende) 
	};
    
	if (élément.properties.dash === true) {
		styleMLS.dashArray = ''5,10'';
	}

    var élémentsMLS = L.polyline(coordsMLS, styleMLS);
    élémentsMLS._estSélectionné = false;

    élémentsMLS.on({
        click: function(e) {
            e.target._estSélectionné = true;
            e.target.setStyle({ color: "#ff6600", weight: 10, opacity: 0.5 });
        },
        popupclose: function(e) {
            e.target._estSélectionné = false;
            e.target.setStyle({ color: couleurOrigine, weight: 3, opacity: 1 });
        },
        mouseover: function(e) {
            if (flagHoverSurlignage && !e.target._estSélectionné) {
                e.target.setStyle({ color: ''red'', weight: 6, opacity: 0.6 });
            }
        },
        mouseout: function(e) {
            if (flagHoverSurlignage && !e.target._estSélectionné) {
                e.target.setStyle({ color: couleurOrigine, weight: 3, opacity: 1 });
            }
        }
    });
    
    tabEltsMLSLeg.push(élémentsMLS);
    élémentsMLS.bindPopup(contenuFinalPopup, optionsPopup);
    // Réseau routier : mémorise la valeur RD + le niveau 
    if (vueCouranteEtiquetteRD) {
        élémentsMLS.options.rdLabel = (élément.properties["RD "] || élément.properties["RD"] || propTrim(élément.properties, "Numero")).toString().trim();
        élémentsMLS.options.rdLabelColor = couleurOrigine;
        var niveauRD = propTrim(élément.properties, "Niveau") || (élément.properties["legende"] || "").toString();
        élémentsMLS.options.rdProximite = /proximit/i.test(niveauRD);
        // Tooltip  désactivé pour le réseau routier. Pour le réactiver, décommenter la ligne ci-dessous :
        //élémentsMLS.bindTooltip(texteTooltip, optionsTooltip);
		  // Les couches itinéraires cyclables gardent leur infobulle
        if (vueCouranteInfobulle) {
            élémentsMLS.bindTooltip(texteTooltip, optionsTooltip);
        }
    } else {
        élémentsMLS.bindTooltip(texteTooltip, optionsTooltip);
    }
}

		if (élément.properties.couleur && élément.properties.legende && élément.geometry.type == "MultiPolygon"){
			var coordsMP = flipGeoJSON(élément.geometry.coordinates);
			var coucheMP = L.polygon(coordsMP, {
				color: élément.properties.couleur, 
				nomCoucheMPEtCouleur: élément.properties.nomcouche.concat(élément.properties.couleur).concat("||").concat(élément.properties.legende),
				fill: true
			});
			tabEltsMPLeg.push(coucheMP);
			coucheMP.polygoneDessus = estCouchePolygoneDessus(élément.properties.nomcouche);
			var tooltipCourt = tableauContenuTooltip.slice(0, 2).join("<br />");			
			coucheMP.bindPopup(contenuFinalPopup, optionsPopup).bindTooltip(tooltipCourt, { sticky: true, opacity: 0.9, className: ''tooltip-polygone'' });
		}
	}	
	
	nettoyerValNulles();
	formaterLienHttp();	
	surlignerElt();		
	creerTabLegende();
	creerPopupEtLegende();
	}
	
	function creerIconeCusto (élément, latlng) {
		if (élément.properties.icone) {	
			presenceIcone = true;			
			var geojsonIcone = L.icon({iconUrl: élément.properties.icone, iconSize: [38,38], iconAnchor: [19,39], popupAnchor: [-1,-39]});
			return L.marker(élément.geometry.coordinates.slice().reverse(), {icon: geojsonIcone});
		}
		else {
			presenceIcone = false;
			var customIcone = new L.Icon({iconUrl: "/Ressources/API_JS/images/marker-icon.png", iconSize: [14,30], iconAnchor: [7,31], popupAnchor: [-1,-31]});
			return L.marker(latlng, {icon: customIcone});
		}
	}

	tabCoucheMG = [];	
	for (i=0; i < tabCoucheMetier.length; i++){
	    var donneesCouche = tabCoucheMetier[i][0];
	    
	    // Convertir couche MultiPoint à 1 element[[x, x]] en Point
	    var aDesMultiPoints = donneesCouche && donneesCouche.features && 
	        donneesCouche.features.some(function(f) { 
	            return f.geometry && f.geometry.type === ''MultiPoint''; 
	        });	    
	    if (aDesMultiPoints) {
	        donneesCouche.features.forEach(function(feature) {
	            if (feature.geometry && feature.geometry.type === ''MultiPoint'') {
	                feature.geometry.type = ''Point'';
	                feature.geometry.coordinates = feature.geometry.coordinates[0];
	            }
	        });
	    }
	    // vue ciblée pour étiquette RD (réf. nomVues) 
	    vueCouranteEtiquetteRD = (typeof nomVues !== "undefined" && vuesEtiquetteRD.some(function(v){return v===normaliserNomVue(nomVues[i]);}));
	    vueCouranteTroncon = (typeof nomVues !== "undefined" && normaliserNomVue(nomVues[i]).indexOf("troncon") !== -1);
		vueCouranteInfobulle = (typeof nomVues !== "undefined" && vuesInfobulleGardee.some(function(v){return v===normaliserNomVue(nomVues[i]);}));
	    // gestion couche multipoint a un element
		donneesCouche.features.forEach(function(feature) {
			if (
				feature.geometry &&
				feature.geometry.type === "MultiPoint" &&
				Array.isArray(feature.geometry.coordinates) &&
				feature.geometry.coordinates.length === 1
			) {
				feature.geometry = {
					type: "Point",
					coordinates: feature.geometry.coordinates[0]
				};
			}
		});
		
		tabCoucheMG.push(L.geoJson(donneesCouche, {
	        style: styleCoucheMétier, 
	        onEachFeature: traiterEltsCouche, 
	        pointToLayer: creerIconeCusto
	    }));
	}
	
	// Alimenter markersOmsCouche avec tous les marqueurs des couches Point
		for (i=0; i < tabCoucheMG.length; i++) {
			if (tabCoucheMetier[i][0] && 
				tabCoucheMetier[i][0].features && 
				tabCoucheMetier[i][0].features.some(feature => 
					feature.geometry && feature.geometry.type === ''Point''
				)) {
				tabCoucheMG[i].eachLayer(function(layer) {
					if (layer instanceof L.Marker) {
						markersOmsCouche.push(layer);
					}
				});
			}
		}
	
	}	
	

	this.dessinerCarte = function () {	
	
		this.conteneurId = conteneurId;
		this.coordCarte = [43.96, 4.1];		
		this.zoomInitial = 9.6;
		
		maPosition = L.Permalink.getMapLocation();
		
		if (L.Browser.mobile) {this.zoomInitial = 8.7}
		if (screen.width < 1920 && !L.Browser.mobile) {this.zoomInitial = 9.6}
		if (valeurTitre1.startsWith("Graflex")) {
			this.zoomInitial = maPosition.zoom;
			this.coordCarte = maPosition.center;
		}
		if (!valeurTitre1.endsWith("3D")) {this.zoomSnap = 0.1;} else {this.zoomSnap = 1;}	

		if (valeurTitre1.endsWith("Alès") || valeurTitre1.startsWith("UT Alès")) {	
			this.coordCarte = [44.03, 4];
			this.zoomInitial = 10.65;
		} 
		else if (valeurTitre1.endsWith("UT de Bagnols") || valeurTitre1.startsWith("UT Bagnols-sur-Cèze")) {	
			this.coordCarte = [44.08,4.55];
			this.zoomInitial = 10.6;
		} 
		else if (valeurTitre1.endsWith("UT de Bessèges") || valeurTitre1.startsWith("UT Bessèges")) {
			this.coordCarte = [44.2333,4.2607];
			this.zoomInitial = 10.8;
		} 
		else if (valeurTitre1.endsWith("UT du Vigan") || valeurTitre1.startsWith("UT Le Vigan")) {
			this.coordCarte = [44.0232,3.6936];
			this.zoomInitial = 10.8;
		} 
		else if (valeurTitre1.endsWith("UT de Vauvert") || valeurTitre1.startsWith("UT Vauvert")) {
			this.coordCarte = [43.7,4.38];
			this.zoomInitial = 10.65;
		}  
		
		const fondParDefaut = window.location.href.includes(''Graflex'') ? groupeOrthoRoad : cartoDB;
		
		maCarte = L.map(this.conteneurId, {
			center: this.coordCarte,
			zoom: this.zoomInitial,	
			zoomSnap: this.zoomSnap,
			layers: fondParDefaut,
			zoomControl: false,
			attributionControl: false,
			closePopupOnClick: false,
			preferCanvas: true
		});	

		// Couches actives a l ouverture : parametre _caseacocher de vershtml_n ("0" par defaut = aucune).
		// Liste de 0/1 separes par des virgules, dans l ordre des vues (_nom_vue) : "1,0,1" affiche les couches 1 et 3.
		// Position absente = couche masquee ; liste plus longue que le nombre de couches = ignoree en entier.
		// Ne sert qu aux couches SANS propriete legende : pour les autres, afficherlegouverture decide.
		// Un "1" sur une couche avec legende ajoute toute la couche en double des groupes de legende,
		// et l oeil de la sidebar ne la masque pas.
		var strCaseACocher = "' || _caseacocher || '";
		var tabCaseACocher = [];
		tabCaseACocher = strCaseACocher.split(",");
		if (tabCaseACocher.length <= tabCoucheMetier.length) {
			for (i=0; i < tabCaseACocher.length; i++){
				if (tabCaseACocher[i] == "1"){
					tabCoucheMG[i].addTo(maCarte);
				}
			}
		}

		// Priorité affichage selon type geom couche
		// Points dessus
		var zIndexDynamiquePoints = 200000;
		var zIndexReactivation = 1000000;
		var timerArrierePlan = null;
		// vrai pendant un clic sur un element de legende de la sidebar (phase de capture : avant le plugin legende qui ajoute la couche)
		var clicItemLegende = false;
		document.addEventListener("click", function(e) {
			if (!e.target.closest || !e.target.closest(".leaflet-legend-item-clickable")) return;
			clicItemLegende = true;
			setTimeout(function() { clicItemLegende = false; }, 0);
		}, true);
		// fixe la priorite d une icone et la memorise (zIndexPriorite), pour la restaurer apres un spiderfy
		function fixerPrioritePoint(marqueur, zIndex) {
			marqueur.zIndexPriorite = zIndex;
			marqueur.setZIndexOffset(zIndex);
		}
		maCarte.on("layeradd", function(e) {
			var coucheAjoutee = e.layer;
			if (coucheAjoutee instanceof L.Marker) {
				fixerPrioritePoint(coucheAjoutee, zIndexDynamiquePoints++);
			} 
			else if (coucheAjoutee.eachLayer) {
				// groupe de points legende rallume par l oeil de la couche : reprend la priorite fixee a ouverture (zIndexLegende) pour ne pas inverser l ordre
				// rallume par un clic sur son element de legende : passe devant les autres (zIndexReactivation)
				var groupeLegende = (coucheAjoutee.zIndexLegende !== undefined) && !clicItemLegende;
				var zIndexGroupe = groupeLegende ? coucheAjoutee.zIndexLegende : zIndexReactivation;
				var contientPoints = false;
				coucheAjoutee.eachLayer(function(enfant) {
					if (enfant instanceof L.Marker) {
						fixerPrioritePoint(enfant, zIndexGroupe);
						contientPoints = true;
					}
				});
				if (contientPoints && !groupeLegende) {
					zIndexReactivation += 100;
				}
			}
			// Polygones dessous, sauf couches de couchesPolygoneDessus : ajoutees en dernier, elles restent au-dessus des lignes
			clearTimeout(timerArrierePlan);
			timerArrierePlan = setTimeout(function() {				
				for (var i = 0; i < tabCoucheMG.length; i++) {
					if (maCarte.hasLayer(tabCoucheMG[i])) {
						var donnees = tabCoucheMetier[i][0];
						if (donnees && donnees.features && donnees.features.length > 0) {
							var isPolygon = donnees.features[0].geometry.type.includes("Polygon");						
							if (isPolygon && !estCouchePolygoneDessus(donnees.features[0].properties.nomcouche)) {
								tabCoucheMG[i].bringToBack();
							}
						}
					}
				}	
				// polygones de la legende repousses sans cela pourrait repasser au-dessus des lignes apres une activation
				for (var k = 0; k < tabEltsMPLeg.length; k++) {
					if (maCarte.hasLayer(tabEltsMPLeg[k]) && !tabEltsMPLeg[k].polygoneDessus) tabEltsMPLeg[k].bringToBack();
				}
			}, 20); 
		});

		// FdC N&B plus foncé pr carto surveillance réseau
		if (valeurTitre1.includes("Surveillance du r")) {
		  function appliquerContrasteFond() {
			const tilePane = maCarte.getPane(''tilePane'');
			if (tilePane) {
			  tilePane.style.filter = maCarte.hasLayer(cartoDB)
				? ''brightness(0.87) contrast(1.1)''
				: '''';
			}
		  }
		  // Application à l’ouverture
		  appliquerContrasteFond();
		  // Réapplication après chaque changement de fond
		  maCarte.on(''baselayerchange'', appliquerContrasteFond);
		}
		
		// ctrl zoom
		if (!L.Browser.mobile){
			var ctrlZoom = L.control.zoom({zoomInTitle: "Zoom avant", zoomOutTitle: "Zoom arrière"});
			ctrlZoom.addTo(maCarte);
		}
		
		// copyright
		var copyright = L.control.attribution({position:"bottomleft"});
		copyright.setPrefix(false).addAttribution("<a href=''https://intranet.gard.fr/fr/organigramme/organigramme-presidente-fr/organigramme-direction-generale-des-services-fr/organigramme-dgs-direction-fr/organigramme-dga-mobilites-et-logistique-fr/organigramme-dmr-direction-de-la-mobilite-et-des-routes-fr/organigramme-dgaml-dapp-pole-systemes-d-information-fr.html'' target=''_blank''>Pôle Systèmes d''Information (DGaML - DMR)</a>");
		copyright.addTo(maCarte);
		
		// Echelle 
		ctrlScale = L.control.scale({position: "bottomleft", imperial: false});
		ctrlScale.addTo(maCarte);

		// Bloc legende
		function filtrerDoublons(tableau) {
			let tabResultat = [];
			let eltsTrouves = new Set(); 
	
			for (let i = 0; i < tableau.length; i++) {
				let eltsTrouvesTxt = JSON.stringify(tableau[i]);
				
				// Si le texte n''est pas encore dans Set, on l''ajoute
				if (!eltsTrouves.has(eltsTrouvesTxt)) {
					tabResultat.push(tableau[i]);
					eltsTrouves.add(eltsTrouvesTxt);
				}
			}
			return tabResultat; 
		}	
		
		if (presenceLegende) {	
			tabNettoyé = filtrerDoublons(tabComposantLeg);
	
				for (i=0; i<tabNettoyé.length; i++){
					if (tabNettoyé[i][0] == "MultiLineString"){
						tabNettoyé[i][0] = "polyline";
						}
					if (tabNettoyé[i][0] == "MultiPolygon" ){
						tabNettoyé[i][0] = "polygon";
					}
					if (tabNettoyé[i][0] == "Point") {
						tabNettoyé[i][0] = "image";
					}
				}	
	
				// Tri stable de tabNettoyé pour s''aligner sur l''ordre imposé par Object.assign
				tabNettoyé = tabNettoyé.map((item, index) => ({ item, index }))
					.sort((a, b) => {
						function getPrio(type) {
							if (type === "image") return 1;
							if (type === "polyline") return 2;
							if (type === "polygon") return 3;
							return 4;
						}
						var prioA = getPrio(a.item[0]);
						var prioB = getPrio(b.item[0]);
						
						// On force l''ordre : Points, Lignes, Polygones
						if (prioA !== prioB) return prioA - prioB;
						// A type égal, on conserve l''ordre d''apparition d''origine
						return a.index - b.index;
					})
					.map(obj => { obj.item[7] = obj.index; return obj.item; });			
	
			// regroupement elements legende uniques par type geom
			ordreMarkerLeg = groupBy(tabEltsMarkerLeg, "options.cleUniqueLegende");	
			ordreMLSLeg = groupBy(tabEltsMLSLeg, "options.nomCoucheMLSEtCouleur");	
			ordreMPLeg = groupBy(tabEltsMPLeg, "options.nomCoucheMPEtCouleur");
			
			var listeCouchesLeg = Object.assign({}, ordreMarkerLeg, ordreMLSLeg, ordreMPLeg);

			var tabCouchesLGLeg = Object.values(listeCouchesLeg).map(listOfCouches => L.layerGroup(listOfCouches));
			//console.log("tabCouchesLGLeg : ", tabCouchesLGLeg);
			
			for (i=0; i < tabCouchesLGLeg.length; i++){
				if (tabNettoyé[i][4] === true || typeof tabNettoyé[i][4] === "undefined" ){
					tabCouchesLGLeg[i].addTo(maCarte);
				}
			}
			for (i=0; i < tabNettoyé.length; i++){
				if (typeof tabNettoyé[i][4] === "undefined"){
					tabNettoyé[i][4] = true;
				}
			}	
			for (i=0; i<tabNettoyé.length; i++){
					tabNettoyé[i][4] = !tabNettoyé[i][4];
			}
		
			//console.log("tabNettoyé : " , tabNettoyé);
		
			tabCtrlLegendeObj = [];
			for (i=0; i < tabNettoyé.length; i++) {
				tabCtrlLegendeObj.push({
					label: tabNettoyé[i][1],
					type: tabNettoyé[i][0],
					color: tabNettoyé[i][2],
					url: tabNettoyé[i][3],
					inactive: tabNettoyé[i][4],
					nomCouche: tabNettoyé[i][5],
					layers: tabCouchesLGLeg[i],
					ordreLegende: tabNettoyé[i][6],
					originalIndex: tabNettoyé[i][7]
				});
			}

			// rétablit ordre passage couches lignes dans bloc legende
			tabCtrlLegendeObj.sort(function(a, b) { return a.originalIndex - b.originalIndex; });

			// Z-index décroissant pour les couches points légende au chargement initial: le 1er libellé légende sera affiché par-dessus les autres sur la carte
			var zIndexLegPoints = 900000;
			for (var idx = 0; idx < tabCtrlLegendeObj.length; idx++) {
				if (tabCtrlLegendeObj[idx].type === "image") {
					// memorise la priorite du groupe, reappliquee par le layeradd quand l oeil de la couche le rallume
					tabCtrlLegendeObj[idx].layers.zIndexLegende = zIndexLegPoints;
					tabCtrlLegendeObj[idx].layers.eachLayer(function(layer) {
						if (layer instanceof L.Marker) {
							fixerPrioritePoint(layer, zIndexLegPoints);
						}
					});
					zIndexLegPoints -= 1000;
				}
			}
		
			// tri des libelles legende lignes
			(function trierLignesDansChaqueCouche() {
				function estUneLigne(type) {
					var typeMin = (type || "").toLowerCase();
					return typeMin === "polyline" || typeMin.includes("line");
				}
				var emplacements = {};
				for (var k = 0; k < tabCtrlLegendeObj.length; k++) {
					var entree = tabCtrlLegendeObj[k];
					if (!estUneLigne(entree.type)) continue;
					(emplacements[entree.nomCouche] = emplacements[entree.nomCouche] || []).push(k);
				}
				Object.keys(emplacements).forEach(function(nomC) {
					var positions = emplacements[nomC];
					if (positions.length < 2) return;
					var entrees = positions.map(function(p) { return tabCtrlLegendeObj[p]; });
					// ordre_legende (tri metier) prioritaire sur le tri alphanumerique.
					function ordreMetier(v) {
						if (v === null || v === undefined || v === "") return null;
						var n = Number(v);
						return isNaN(n) ? null : n;
					}					
					entrees.sort(function(a, b) {
						if (a.inactive !== b.inactive) return a.inactive ? 1 : -1;
						var oA = ordreMetier(a.ordreLegende), oB = ordreMetier(b.ordreLegende);
						if (oA !== null && oB !== null) return oA !== oB ? oA - oB : a.originalIndex - b.originalIndex;
						if (oA !== null) return -1;   // les libelles avec ordre_legende passent devant
						if (oB !== null) return 1;
						return a.label.localeCompare(b.label, ''fr'', { numeric: true, sensitivity: ''base'' });
					});
					positions.forEach(function(p, i) { tabCtrlLegendeObj[p] = entrees[i]; });
				});
			}) ();

			// Expose les items légende groupés par couche pour injection dans la sidebar.
			window.modernLegendeParCouche = {};
			for (i = 0; i < tabCtrlLegendeObj.length; i++) {
				var nomC = tabCtrlLegendeObj[i].nomCouche;
				if (!window.modernLegendeParCouche[nomC]) {
					window.modernLegendeParCouche[nomC] = [];
				}
				window.modernLegendeParCouche[nomC].push(tabCtrlLegendeObj[i]);
			}
				
			// legende sur 2 col si nbr elts legende > 27. Répartition egale entre 2 col gérée dans plugin legend.js
			var nbrColonnes = (tabCtrlLegendeObj.length > 27) ? 2 : 1;
			blocLegende = L.control.Legend({title: null, position: "bottomright", opacity: 0.9, column: nbrColonnes, legends: tabCtrlLegendeObj});
			//blocLegende.addTo(maCarte);	
			if (nbrColonnes === 2) {
				var containerLeg = maCarte.getContainer().querySelector(''.leaflet-legend-contents'');
				if (containerLeg) containerLeg.classList.add(''deux-colonnes'');
				requestAnimationFrame(function(){ ajusterLargeurColonnesLegende(); });
			}
		
		}						
	
		tabNettoyé = filtrerDoublons(tabGeomCouche);	
			
		for (i=0; i < tabNettoyé.length; i++) {
			// On s''assure que les polygones initiaux restent bien au fond
			if (tabNettoyé[i][0] == "MultiPolygon")  {
				tabCoucheMG[i].bringToBack();
			}
			// Sécurité pour nommer les couches vides/anonymes (à conserver !)
			if (tabNettoyé[i][1] == null) {
				tabNettoyé[i][1] = "Couche " + (i+1);
			}	
		}
		// Empilement a ouverture, du DESSUS vers le DESSOUS : lignes et polygones legende/sidebar. Les polygones passent ainsi toujours sous les lignes.	
		// bringToBack place l''element tout au fond : l''ordre de traitement correspond donc a l''ordre d''affichage, du haut vers le bas.
		function estPolygone(couche) { return couche instanceof L.Polygon; }
		function repousserCouchesSidebar(filtre) {
			for (var k = 0; k < tabCoucheMG.length; k++) {
				if (!maCarte.hasLayer(tabCoucheMG[k])) continue;
				// parcours a l''envers : bringToBack place au fond, donc traiter du dernier au premier laisse le DERNIER troncon du GeoJSON au-dessus
				var sousCouches = tabCoucheMG[k].getLayers();
				for (var m = sousCouches.length - 1; m >= 0; m--) {
					if (sousCouches[m].bringToBack && filtre(sousCouches[m])) sousCouches[m].bringToBack();
				}
			}
		}
		
		// polygones de couchesPolygoneDessus traites en premier : ils restent au-dessus des lignes
		for (i=0; i < tabEltsMPLeg.length; i++) { if (tabEltsMPLeg[i].polygoneDessus) tabEltsMPLeg[i].bringToBack(); }
		repousserCouchesSidebar(function(couche) { return estPolygone(couche) && couche.polygoneDessus; });
		for (i=0; i < tabEltsMLSLeg.length; i++) { tabEltsMLSLeg[i].bringToBack(); }
		repousserCouchesSidebar(function(couche) { return !estPolygone(couche); });
		for (i=0; i < tabEltsMPLeg.length; i++) { if (!tabEltsMPLeg[i].polygoneDessus) tabEltsMPLeg[i].bringToBack(); }
		// autres polygones toujours dessous
		repousserCouchesSidebar(function(couche) { return estPolygone(couche) && !couche.polygoneDessus; });

		// gestion des fonds 		
		const fondsVectoriels = [
			mapTilerEpure,
			MapTilerNoiretBlanc,
			MapTilerStandard
		];

		// seuil Leaflet restauré sur les fonds raster
		const seuilAnimZoom = maCarte.options.zoomAnimationThreshold;

		maCarte.on("baselayerchange", function (e) {

			const estVectoriel = fondsVectoriels.includes(e.layer);

			//sans anim (saccade)
			maCarte.options.zoomAnimation = !estVectoriel;
			// reset anim et zoom pr fond raster choisi après un MapTiler
			maCarte.options.zoomAnimationThreshold = estVectoriel ? 0 : seuilAnimZoom;
			
			// scroll ralentit
			/*maCarte.options.wheelPxPerZoomLevel = estVectoriel ? 120 : 60;
			maCarte.options.wheelDebounceTime = estVectoriel ? 100 : 40;*/

			// Micro-zoom exécuté une seule fois au changement de fond vectoriel
			if (estVectoriel) {
				const zoomActuel = maCarte.getZoom();

				maCarte.setZoom(zoomActuel + 0.2, {
					animate: false
				});

				requestAnimationFrame(function () {
					maCarte.setZoom(zoomActuel, {
						animate: false
					});
				});
			}
		});

		var fondsCarte = {	
			"cartoDB N&B": cartoDB,				
			"Plan IGN": MapTilerStandard,
			"Ortho IGN": orthoIGN,
			"Ortho IGN & BDTopo" : groupeOrthoRoad,
			"Plan IGN N&B": MapTilerNoiretBlanc,
			"Plan IGN épuré": mapTilerEpure,						
		};		
	
		var tabCtrlboxNom = [];
		var libelleCouche = {};
		for (i=0; i < nbreDeVues; i++) {	
			// Nombre d''éléments de la couche GeoJSON, ajouté entre parenthèses au libellé.
			var nbEltsCouche = tabCoucheMG[i].getLayers().length;
			var coucheVide = false;
			if (nbEltsCouche === 1) {
				var eltUnique = tabCoucheMG[i].getLayers()[0];
				if (eltUnique && eltUnique.feature && eltUnique.feature.properties
					&& eltUnique.feature.properties["Couche"] === "Couche vide") {
					nbEltsCouche = 0;
					coucheVide = true;
				}
			}
			// affichage couches vide et non vides dans sidebar
			var libelleCoucheNb = coucheVide
				? tabNettoyé[i][1].replace(/<\/span>\s*$/, " (0)</span>")
				: tabNettoyé[i][1] + " (" + nbEltsCouche + ")";
			tabCtrlboxNom.push({nom: libelleCoucheNb, couche: tabCoucheMG[i]});
		}	
		// alim box couches
		libelleCouche = Object.assign({}, ...tabCtrlboxNom.map(item => ({ [item.nom]: item.couche })));
		//console.log("libelleCouche : " , libelleCouche);
	
		// Box des couches 
		ctrlBoxCouches = L.control.layers(fondsCarte, libelleCouche, {collapsed: false});
		ctrlBoxCouches.addTo(maCarte);
	}

	this.zoomObjet = function () {	
	if (clicZoomActif){
		function zoomPolyG(carte, coucheGeojson) {
			coucheGeojson.on("click", function zoomPoly (evt) {
				carte.fitBounds(evt.layer.getBounds(), {maxZoom: 17});
				});
		}		
		function zoomMarkerG(carte, coucheGeojson) {
			coucheGeojson.on("click", function zoomMarker(evt) {
				var maxZ = valeurTitre1.endsWith("3D") ? 19 : 17;
				var pos = evt.layer._omsData ? evt.layer._omsData.usualPosition : evt.layer.getLatLng();
				setTimeout(function() {
					carte.setView(pos, maxZ);
				}, 200);
			});
		}
		
		for (i=0; i < nbreDeVues; i++) {
			if (tabNettoyé[i][0] == "Point" || tabNettoyé[i][0] == "MultiPoint") {							
				zoomMarkerG(maCarte, tabCoucheMG[i]);			
			}
			else if (tabNettoyé[i][0] == "MultiLineString") {
				zoomPolyG(maCarte, tabCoucheMG[i]);
			}
		}
		
		function créerSurlignageClicLeg (couche) {
			couche.setStyle({
				color: "#ff6600",
				weight: 10,
				opacity: 0.6
			});
		}
		function resetSurlignageLeg (couche, coucheCouleur) {		
			couche.on("popupclose", function ResetSurlignageL(){
				couche.setStyle({							
					color: coucheCouleur,
					weight: 3,
					opacity: 1
				});
			});
		}
		function zoomPolyLeg(carte, coucheLine, coucheLineColor) {
			coucheLine.on("click", function zoomPolyL () {
				carte.fitBounds(coucheLine.getBounds(), {maxZoom: 17});		
				créerSurlignageClicLeg(coucheLine);
				resetSurlignageLeg(coucheLine, coucheLineColor);
			});
		}	
		function surlignagePolyLeg(coucheLine, coucheLineColor) {
			coucheLine.on("click", function () {
				créerSurlignageClicLeg(coucheLine);
				resetSurlignageLeg(coucheLine, coucheLineColor);
			});
		}	

		for (i=0; i < tabEltsMLSLeg.length; i++){
			zoomPolyLeg(maCarte, tabEltsMLSLeg[i], tabEltsMLSLeg[i].options.color); 
		}
		// pas de zoom sur polygones
		for (i=0; i < tabEltsMPLeg.length; i++){
			surlignagePolyLeg(tabEltsMPLeg[i], tabEltsMPLeg[i].options.color);  
		}

		function zoomMarkerLeg(carte, couchePt) {
		    // Pour les markers spiderfiés
		    couchePt.on("popupopen", function(evt) {
		        var maxZ = valeurTitre1.endsWith("3D") ? 19 : 17;
		        carte.setView(evt.popup.getLatLng(), maxZ);
		    });
		    // Pour les markers non spiderfiés
		    couchePt.on("click", function() {
		        var maxZ = valeurTitre1.endsWith("3D") ? 19 : 17;
		        carte.fitBounds([couchePt.getLatLng()], {maxZoom: maxZ});
		    });
		}
		
		for (i=0; i < tabEltsMarkerLeg.length; i++){
			zoomMarkerLeg(maCarte,tabEltsMarkerLeg[i]);
		}
	}	
	else {
		function créerSurlignageClicLeg (couche) {
			couche.setStyle({
				color: "#ff6600",
				weight: 10,
				opacity: 0.6
			});
		}
		function resetSurlignageLeg (couche, coucheCouleur) {		
			couche.on("popupclose", function ResetSurlignageL(){
				couche.setStyle({							
					color: coucheCouleur,
					weight: 3,
					opacity: 1
				});
			});
		}
		function zoomPolyLeg(carte, coucheLine, coucheLineColor) {
			coucheLine.on("click", function zoomPolyL () {	
				créerSurlignageClicLeg(coucheLine);
				resetSurlignageLeg(coucheLine, coucheLineColor);
			});
		}	

		for (i=0; i < tabEltsMLSLeg.length; i++){
			zoomPolyLeg(maCarte, tabEltsMLSLeg[i], tabEltsMLSLeg[i].options.color);			
		}
		for (i=0; i < tabEltsMPLeg.length; i++){
			zoomPolyLeg(maCarte, tabEltsMPLeg[i], tabEltsMPLeg[i].options.color);			
		}	
	}
	}
		
	this.limiteAdmin = function(limite) {
	
		// priorité affichage basse - création du pane une seule fois
		if (!maCarte.getPane(''limitePane'')) {
			maCarte.createPane(''limitePane'');
			maCarte.getPane(''limitePane'').style.zIndex = 200;
		}
		
		var styleLimiteStandard = {
			color: "#757171",
			weight: 3,
			interactive: false,
			fill: false
		};
	    var styleLimiteOrtho = {
			color: "white",
			weight: 3,
			interactive: false,
			fill: false
		};
		
		function verifBaseLayer() {
			if (maCarte.hasLayer(orthoIGN) || maCarte.hasLayer(groupeOrthoRoad)) {
			// fond sombre pour masquer coutures tuiles ortho
				coucheLimiteAdmin.setStyle(styleLimiteOrtho);
				maCarte.getContainer().style.background = "#3a4a3a";
			} else {
				coucheLimiteAdmin.setStyle(styleLimiteStandard);
				maCarte.getContainer().style.background = "";
			}
		}
		var coucheLimiteAdmin = L.geoJson(limite, {
			style: styleLimiteStandard,
			pane: ''limitePane''
		});
		
		verifBaseLayer();
		
		maCarte.on("baselayerchange", function(e) {
			verifBaseLayer();
		});
		coucheLimiteAdmin.addTo(maCarte);
    }

	this.coordGPS = function () {
		function copierDansPressePapier(texte) {
			if (navigator.clipboard) {
				return navigator.clipboard.writeText(texte);
			}
			var ta = document.createElement(''textarea'');
			ta.value = texte;
			ta.style.position = ''fixed'';
			ta.style.opacity = ''0'';
			document.body.appendChild(ta);
			ta.select();
			document.execCommand(''copy'');
			document.body.removeChild(ta);
			return Promise.resolve();
		}
		// clic droit box gps a partir de zoom 15 proche
		maCarte.on(''contextmenu'', function (event) {
			if (maCarte.getZoom() >= 15) {
				var lat = event.latlng.lat.toFixed(5);
				var lng = event.latlng.lng.toFixed(5);
				var texteCoord = lat + '', '' + lng;
			
				var contenu = ''<div style="display:inline-flex; align-items:center; gap:5px;">'' +
					''<strong>GPS</strong>: '' + texteCoord +
					''<button id="btnCopierGPS" title="Copier les coord." '' +
					''style="cursor:pointer; padding:3px 6px; font-size:12px; line-height:1; '' +
					''background:#f5f5f5; border:1px solid #ccc; border-radius:3px;">'' +
					''<i class="fa-regular fa-copy"></i></button></div>'';

				var fenetreCoord = L.popup({ closeButton: false, className: ''popupgps'' })
					.setLatLng(event.latlng)
					.setContent(contenu)
					.openOn(maCarte);

				setTimeout(function () {
				    // Réduction des marges de la popup
					var contentNode = fenetreCoord.getElement().querySelector(''.leaflet-popup-content'');
					if (contentNode) {
						contentNode.style.margin = ''7px 10px'';
					}
					var btn = document.getElementById(''btnCopierGPS'');
					if (btn) {
						btn.addEventListener(''click'', function () {
							copierDansPressePapier(texteCoord).then(function () {
								btn.innerHTML = ''<i class="fa-solid fa-check" style="color:#2e7d32;"></i>'';
								setTimeout(function () {
									btn.innerHTML = ''<i class="fa-regular fa-copy"></i>'';
								}, 2000);
							});
						});
					}
				}, 50);

				maCarte.on(''click'', function () {
					maCarte.closePopup(fenetreCoord);
				});
			}
		});
	}

	this.recentrer = function () {
		var ctrlRecentrer = L.easyButton("fa-refresh fa-lg", function (btnR, carteR) {
			carteR.setView(carteLeaflet.coordCarte, carteLeaflet.zoomInitial)
			}, "Recentrer la carte", {position: "topleft"});
		ctrlRecentrer.button.style.width = "26px";
		ctrlRecentrer.button.style.height = "26px";
        ctrlRecentrer.addTo(maCarte);
	ctrlRecentrer.button.classList.add(''btn-recentrer'');
    }
	
this.rechercherLieu = function() {		
	var ctrlRechLieu = L.geoportalControl.SearchEngine({
		position: "topleft",
		collapsed: true,
		displayAdvancedSearch: false,
		displayMarker: true,
		markerStyle: "blue",
		zoomTo: 17,
		placeholder: "Rechercher un lieu...",
		autocompleteOptions: {
			triggerGeocode: true,
			triggerDelay: 300,
			serviceOptions: {
				filterOptions: {
					territory: ["30", "34", "48", "07", "84", "13"]
				}
			}
		}
	});
	maCarte.addControl(ctrlRechLieu);
}

this.widgetMeteo = function() {
	initWidgetMeteo({
		// null = données réelles - exemple : var TEST_J: [{color_id:2, phenomenon_id:6}]
		TEST_J:  null, 
		TEST_J1: null  
	});
};

this.importFichier = function () {	
    let indexSpatialImport = {};
    let couchesImportées = [];
    let metadonneesCouches = [];
    let indexCouche = 0;
    let coucheEffacée = false;

    var btnImporter = L.Control.betterFileLayer({
		style: function(feature) {
		    let couleur = feature.properties.couleur 
		               || feature.properties.stroke 
		               || feature.properties.fill 
		               || ''purple'';
		    return {
		        fillColor: couleur,
		        color: couleur,
		        weight: 3,
		        fillOpacity: 0.25,
		        opacity: 1
		    };
		},
        fileSizeLimit: 300000,
        text: { title: "Import de couches"},
        formats:[''.zip'', ''.shp'', ''.csv'', ''.geojson'', ''.gpx'', ''.kml'', ''.kmz'', ''.json'', ''.dbf'', ''.shx'', ''.prj''],
        
        // RÉ-INSERTION DE LA CONFIGURATION CSV
        importOptions: {
            csv: {
                delimiter: '';'',
                latfield: ''latitude'', 
                lonfield: ''longitude''
            }
        },

        // On remplit lindex spatial par type et géométrie
        onEachFeature: function(feature, layer) {        
            if (feature.geometry && feature.geometry.coordinates) {
                let geoKey = feature.geometry.type + "_" + JSON.stringify(feature.geometry.coordinates);
                if (!indexSpatialImport[geoKey]) {
                    indexSpatialImport[geoKey] = { proprietes: [], layers: [] };
                }
                indexSpatialImport[geoKey].proprietes.push(feature.properties);
				indexSpatialImport[geoKey].features = indexSpatialImport[geoKey].features || [];
				indexSpatialImport[geoKey].features.push(feature);
                indexSpatialImport[geoKey].layers.push(layer);
            }
        }	
    });

		// fichier mal formé
		maCarte.on(''bfl:layerloaderror'', function(e) {
			alert("Erreur de chargement : le fichier est mal formé ou dans un format non reconnu.");
		});

		// fichier vide ou sans geom
		maCarte.on(''bfl:layerisempty'', function(e) {
			alert("Le fichier importé ne contient aucune géométrie exploitable.");
		});

		// format inconnu
		maCarte.on(''bfl:filenotsupported'', function(e) {
			alert("Le format du fichier n''est pas supporté.");
		});
		maCarte.on(''bfl:filesizelimit'', function(e) {
			alert("Le fichier \"" + e.layer + "\" dépasse la taille limite autorisée (300 Mo). Import annulé.");
		});

    // traitement post chargement
    maCarte.on(''bfl:layerloaded'', function(e) {
        let fichierImporté = e.layer.options.name || ''Fichier importé'';
		
		// remplacement des icone des points importés
		e.layer.eachLayer(function(l) {
		    // si aucune propriété, injecter le nom de fichier comme clé unique
		    if (l.feature && (!l.feature.properties || Object.keys(l.feature.properties).length === 0)) {
		        l.feature.properties = { [fichierImporté]: "" };
		    }
		    if (l instanceof L.Marker) {
		        // Si la feature a une propriété "icone", on l''utilise
		        if (l.feature && l.feature.properties && l.feature.properties.icone) {
		            l.setIcon(L.icon({
		                iconUrl: l.feature.properties.icone,
		                iconSize: [40, 40],
		                iconAnchor: [12, 25],
		                popupAnchor: [0, -41]
		            }));
		        } 
		    }
		});
		// Synchro index avec injection fallback (au cas où les features de l''index sont distinctes)
		for (let key in indexSpatialImport) {
		    indexSpatialImport[key].features.forEach(function(f) {
		        if (!f.properties || Object.keys(f.properties).length === 0) {
		            f.properties = { [fichierImporté]: "" };
		        }
		    });
		}
        
        for (let key in indexSpatialImport) {
            let groupe = indexSpatialImport[key];
			let propsGroupes = groupe.features ? groupe.features.map(f => f.properties) : groupe.proprietes;
			let estMulti = propsGroupes.length > 1;

            // Tri par année décroissante
            propsGroupes.sort((a, b) => (parseInt(b["Année "] || b["Année"] || 0) - parseInt(a["Année "] || a["Année"] || 0)));

            let htmlParts = [];
            propsGroupes.forEach(function(pps, idx) {
                let details = [];
                // Titre de section gris uniquement si multi
                if (estMulti) {
                    let nom = pps["nomcouche"] || pps["Année "] || pps["Année"] || pps["Route   "] || pps["Route"] || pps["Numéro Route "] || pps.legende || ("Entité " + (idx+1));
                    let label = (pps["Année "] || pps["Année"]) ? "Année " + nom : nom;
                    details.push(construireEntetePopup(pps, label));
                }
                
                details.push("<div style=''padding:5px;''>");
                let corps = [];
                for (let nomPpté in pps) {
                    let k = nomPpté.trim();
                    if (!k.match(/^([Cc]ouleur|[Ll]egende|[Ii]cone|to_timestamp|nomcouche|dash|ordre_legende|leafletsearch|stroke|fill|color|X en WGS84|Y en WGS84)$/i)) {
                        let val = pps[nomPpté];
                        if (val !== null && val !== undefined) {
						let ligne = formaterChampPopup(nomPpté, val);
						k.match(/^([Nn]uméro [Rr]oute|[Nn]umeroroute|[Rr][Dd])$/) ? corps.unshift(ligne) : corps.push(ligne);
                        }
                    }
                }
                details.push(corps.join("<br />"));
                details.push("</div>");
                htmlParts.push(details.join(""));
            });

            // prépa contenu
            let contenuPopup, contenuTooltip;
            
            if (estMulti) {
                let dataGroupJSON = encodeURIComponent(JSON.stringify(propsGroupes));
                let boutonExport = `<div style=''text-align:center; padding:10px; border-top:1px solid #ddd;''>
                    <button onclick=''window.exportTronconCSV("${dataGroupJSON}", "Export")'' class=''btn-export-csv'' style=''cursor:pointer;''>
                    <i class=''fa fa-file-excel-o''></i> Exporter les ${propsGroupes.length} entités (CSV)</button>
                </div>`;
                
                contenuPopup = `<div class=''popup-scroll grille-active''>${htmlParts.join("<hr class=''sep-grille'' />")}</div>${boutonExport}`;
                contenuTooltip = `<b>${propsGroupes.length} entités superposées</b><br/><i>Cliquez pour le détail</i>`;
            } else {
                // Pour les mono : Tooltip et Popup identiques (contenu complet)
                contenuPopup = htmlParts[0];
                contenuTooltip = htmlParts[0];
            }

            // application 
            groupe.layers.forEach(function(l) {
                l.bindPopup(contenuPopup, { maxWidth: 450, minWidth: 200 });
                l.bindTooltip(contenuTooltip, { sticky: true, opacity: 0.9, direction: ''auto'', className: ''tooltip-import'' });
            });
        }
        
        // suppr. par clic droit 
        indexCouche++;
        couchesImportées.push(e.layer);
        metadonneesCouches.push({ layer: e.layer, nom: fichierImporté, index: indexCouche });

        e.layer.on(''contextmenu'', function(event) {
            if (coucheEffacée) return;
            coucheEffacée = true;
            let meta = metadonneesCouches.find(m => m.layer === this);
            if (confirm(`Supprimer la couche "${meta ? meta.nom : ''Fichier''}" ?`)) {
                maCarte.removeLayer(this); 
            }        
            setTimeout(() => { coucheEffacée = false; }, 500);
        });

        indexSpatialImport = {}; // Reset index pour le prochain fichier
    });

    btnImporter.addTo(maCarte);
    window.modernDockSpecificControl(btnImporter, "Importer");
}
	
	this.afficherOutils = function() {  
	
		var sousBoutonsCréés = false;	
		
		var btnMesurer = new L.control.ruler({position: "topleft"});
		var btnIsochrone = new L.geoportalControl.Isocurve({});
		
		// bouton imprimer
		L.Control.BrowserPrint.Utils.registerLayer(
		  L.maptiler.MaptilerLayer,
		  "L.maptiler.MaptilerLayer",
		  function (layer) {
			// Recrée le fond MapTiler actif avec son JSON d''origine avant page print
			var clone = L.maptiler.maptilerLayer({
			  style: layer.options.style,
			  attribution: layer.options.attribution
			});

			// Permet à Browser Print d''attendre le chargement du fond vectoriel
			clone._url = "maptiler-print";
			clone._loading = true;

			clone.once("ready", function () {
			  clone._loading = false;
			});

			return clone;
		  }
		);
		
		var btnImprimer = new L.control.browserPrint({
			title: "Imprimer",
			closePopupsOnPrint: false,
			printModes: [
				L.control.browserPrint.mode.landscape("Vue courante"),
				L.control.browserPrint.mode.auto("Auto Gard"),
				L.control.browserPrint.mode.custom("Sélec. zone", "A4")					
				//L.control.browserPrint.mode.portrait("Portrait"),
			],
		});	

		let sauvegardeStyleLegende = null;

		function sauvegarderStyleLegende(el) {
		    sauvegardeStyleLegende = {
		        el: el,
		        style: el.getAttribute("style") || "",
		        enfants: Array.from(el.querySelectorAll("*")).map(child => ({
		            el: child,
		            style: child.getAttribute("style") || ""
		        }))
		    };
		}
		
		function restaurerStyleLegende() {
		    if (!sauvegardeStyleLegende) return;
		
		    sauvegardeStyleLegende.el.setAttribute("style", sauvegardeStyleLegende.style);
		
		    sauvegardeStyleLegende.enfants.forEach(item => {
		        item.el.setAttribute("style", item.style);
		    });
		
		    sauvegardeStyleLegende = null;
		}		
		
		maCarte.on("browser-print-start", function(e){
			// ajout du ctrl scale au print
			L.control.scale({position: "bottomleft", imperial: false}).addTo(e.printMap);

			//decalage carte a gauche pr print defaut
			if (maCarte.getContainer().classList.contains("leaflet-browser-print--landscape")) {
				setTimeout(function() {e.printMap.panBy([30, 0], { animate: false }); }, 150);
			}
			
			//decalage a gauche et dezoom pr print Auto Gard
			if (maCarte.getContainer().classList.contains("leaflet-browser-print--auto")) {
				setTimeout(function() {
					e.printMap.setZoom(e.printMap.getZoom() - 0.15, { animate: false });
					e.printMap.panBy([60, 0], { animate: false }); 
				}, 150);
			}
			
			if (presenceLegende) {

				//sync état sidebar et print bloc legende
				var legendesAffichees = tabCtrlLegendeObj.filter(function(leg) { return !leg.layers || maCarte.hasLayer(leg.layers); })
					.map(function(leg) { return Object.assign({}, leg, { inactive: false }); });
				blocLegende = L.control.Legend(Object.assign({}, blocLegende.options, {
					legends: legendesAffichees,
					column: (legendesAffichees.length > 27) ? 2 : 1	
				}));
				// aucune entrée affichée : pas de bloc légende vide sur la feuille
				if (!legendesAffichees.length) blocLegende.getContainer().style.display = "none";
			
				blocLegende.addTo(e.printMap);
				
				// diminution taille bloc legende au print
				var conteneurLegReduit = blocLegende.getContainer();
				conteneurLegReduit.style.transform = "scale(0.8)";
				conteneurLegReduit.style.transformOrigin = "bottom right";
			
				// applique la mise en 2 colonnes sur la légende d''impression
				if (blocLegende.options.column === 2) {
					var contenuLegPrint = blocLegende.getContainer().querySelector(''.leaflet-legend-contents'');
					if (contenuLegPrint) contenuLegPrint.classList.add(''deux-colonnes'');
					requestAnimationFrame(function() {
						ajusterLargeurColonnesLegende(e.printMap.getContainer());
					});
				}
	
				// ajuster legende et centrage avant print si hauteur > 400px 	
				setTimeout(function() {
					const conteneurLegende = blocLegende.getContainer();
					const hauteurLegende = conteneurLegende.offsetHeight;
						if (hauteurLegende < 400) {
							return;
						}
						else {
							// sauvegarde état original avant modification
							sauvegarderStyleLegende(conteneurLegende);
							//diminution font size
							const fontSize = 9;
							conteneurLegende.style.fontSize = fontSize + "px";
							conteneurLegende.style.lineHeight = "1.1";
							conteneurLegende.querySelectorAll("*").forEach(function(elementLegende) {
								elementLegende.style.fontSize = fontSize + "px";
								elementLegende.style.lineHeight = "1.1";
							});							
							// dezoom et decalage carte a gauche
							e.printMap.setZoom(e.printMap.getZoom() - 0.1, { animate: false });
							e.printMap.panBy([40, 1], { animate: false });	
						}
				}, 100);
			}	
		});		
	
		maCarte.on("browser-print-end", function(){		
			if (presenceLegende) {			
        		// remet la légende comme avant impression
        		restaurerStyleLegende();
			 	var blocLegendeElement = blocLegende.getContainer();
				blocLegendeElement.style.removeProperty("transform");
				blocLegendeElement.style.removeProperty("transform-origin");
				blocLegendeElement.style.marginTop = ''12px'';
				blocLegendeElement.style.paddingBottom = ''0'';
				blocLegende.remove();
				//blocLegende.addTo(maCarte);
				conteneurStreetView.remove();
				conteneurStreetView.addTo(maCarte);
			}	
		});	
		
		
		// bouton geosearch
		const btnGeosearch = new GeoSearch.GeoSearchControl({
		  position: ''topright'',
		  provider: new GeoSearch.OpenStreetMapProvider(),
		  style: ''button'',
		  searchLabel: ''Coordonnées GPS (lat, lng)'',
		  notFoundMessage: ''Adresse introuvable. Veuillez réessayer.'',
		  showMarker: false
		});

		function activerPopupRaccourci(carte) {
		  const marqueursGeoSearch = [];

		  carte.on(''geosearch/showlocation'', function(result) {
			let label = result.location.label;
			label = label.split('','').slice(0, 3).join('','').trim();		
			const lat = result.location.y.toFixed(5);
			const lon = result.location.x.toFixed(5);

			const popupText = `<b>Coordonnées :</b> ${lat}, ${lon}<br>📍 ${label}`;

		const iconeGeosearch = L.icon({
			  iconUrl: ''/Ressources/API_JS/images/geosearch.png'',
			  iconSize: [40, 41],
			  iconAnchor: [12, 41],
			  popupAnchor: [9, -36]
			});
		const marker = L.marker([result.location.y, result.location.x], { icon: iconeGeosearch })
			  .addTo(carte)
			  .bindPopup(popupText)
			  .bindTooltip(`📍 ${lat}, ${lon}`)
			  .openPopup();

			marqueursGeoSearch.push(marker);
		  });
		
		  carte.on(''click'', function () {
			carte.closePopup(); 
		  });		
		  
		  document.querySelectorAll(''.leaflet-control-geosearch a.leaflet-bar-part'').forEach(btn => {
			btn.addEventListener(''click'', () => {
			  marqueursGeoSearch.forEach(m => carte.removeLayer(m));
			  marqueursGeoSearch.length = 0;
			});
		  });
		}
		
		// outils dockés dans « Outils carte ».
		setTimeout(function () {
			if (!sousBoutonsCréés) {
				btnImprimer.addTo(maCarte);
				window.modernDockSpecificControl(btnImprimer, "Imprimer");
				btnMesurer.addTo(maCarte);
				window.modernDockSpecificControl(btnMesurer, "Mesurer");
				btnIsochrone.addTo(maCarte);
				btnGeosearch.addTo(maCarte);
				setTimeout(function () {
					window.modernDockSpecificControl(btnIsochrone, ''Isochrone'');
					window.modernDockSpecificControl(btnGeosearch, ''Coord GPS'');
				}, 80);
				activerPopupRaccourci(maCarte);
				sousBoutonsCréés = true;
			}
		}, 0);
	}
	
	// aide externalisée dans modern-dock.js
	this.aide = function () { window.aideCarto(maCarte); }

	this.visuEtInfo = function () {		
    // bouton visu
    var tabServices = [];
    if (!valeurTitre1.endsWith("3D")){
        tabServices.push(
            {option: "position", valeur: "bottomright"}, 
            {option: "googleSV", valeur: true}, 
            {option: "panoramax", valeur: true}, 
            {option: "googlemap", valeur: true},
            {option: "Waze", valeur: true},
			{option: "cartes.gouv", valeur: true}
        );
    } else {
        tabServices.push(
            {option: "position", valeur: "bottomright"}, 
            {option: "googleSV", valeur: true}, 
            {option: "panoramax", valeur: true},  
            {option: "googlemap", valeur: true},
            {option: "googleearth", valeur: true}
        );	
    }

    var servicesVisu = Object.assign({}, ...tabServices.map(item => ({[item.option]: item.valeur})));
    ctrlStreetview = L.streetView(servicesVisu);	

    var estActif = false;
    boutonServiceVisu = L.easyButton({
        position: ''bottomright'',
        states: [{
            stateName: ''click'',
            onClick: afficherPluginStreetview,
            title: ''Service Visualisation'',
            icon:''<img src="/Ressources/API_JS/images/icones%20visu/pegman.png">''
        }]	
    });
    
    boutonServiceVisu.button.classList.add(''bouton-service-visu'');
            
    pegmanIcon = new L.Icon({iconUrl: "/Ressources/API_JS/images/streetview2.png", iconSize: [20,36], iconAnchor: [8,33]});
    pegman = L.marker(maCarte.getCenter(),{icon:pegmanIcon});
    maCarte.on("move", function() {
        pegman.setLatLng(maCarte.getCenter()); 
    });
    
    flagBlocVisu = true;
	var resetVerrouVisu = null;
    function afficherPluginStreetview() {					
        if (flagBlocVisu){
            ctrlStreetview.addTo(maCarte);
            pegman.addTo(maCarte).setOpacity(1).setZIndexOffset(1100000);
            boutonServiceVisu.button.classList.add(''bouton-service-visu-actif'');
            flagBlocVisu = false;
        }
        else {
            ctrlStreetview.remove();
            pegman.setOpacity(0);
            boutonServiceVisu.button.classList.remove(''bouton-service-visu-actif'');
            flagBlocVisu = true;
        }
    }
    function masquerPluginStreetview() {
        ctrlStreetview.remove();
        pegman.setOpacity(0);
        boutonServiceVisu.button.classList.remove(''bouton-service-visu-actif'');
        flagBlocVisu = true;
		if (resetVerrouVisu) resetVerrouVisu();
    }
    
    maCarte.on("keydown", function(e) {
        if (!window.rechGoogleEnCours) {
            masquerPluginStreetview();
        }
    });
    
    ajouterHoverEtClic(boutonServiceVisu.button, {
        isVisible: () => !flagBlocVisu,
        afficher: afficherPluginStreetview,
        masquer: masquerPluginStreetview,
		onClose: function(cb) { resetVerrouVisu = cb; }
    });
    
    // bouton info
    var contenuInfo = "<br>" + "' || panel_info || '";
	var fenêtreInfo = new L.control.dialog({size: [380, 435], anchor: [100, 700], position:"topleft", initOpen: true, minSize: [100, 100], maxSize: [500, 600]});
    
    var estOuverte = false;
    function info(carteA) {
        estOuverte = !estOuverte; 
        if (estOuverte) {
           //gestion des hyperliens ds pshell
		   contenuInfo = contenuInfo.replace(/&lt;/g, ''<'')
                        .replace(/&gt;/g, ''>'')
                        .replace(/&#39;/g, "''")
                        .replace(/&amp;/g, ''&'');
			var div = document.createElement(''div'');
			div.innerHTML = contenuInfo;
			fenêtreInfo.setContent(div).addTo(carteA);
			fenêtreInfo._container.classList.add(''dialog-info'');
			fenêtreInfo.freeze();
			
			boutonInfo.button.classList.add(''bouton-info-actif'');				
            carteA.on(''dialog:closed'', function(e) {
                estOuverte = false;
                boutonInfo.button.classList.remove(''bouton-info-actif'');
            });
            
        } else {
            carteA.removeControl(fenêtreInfo);
            boutonInfo.button.classList.remove(''bouton-info-actif'');
        }
    }
    
    var boutonInfo = L.easyButton("fa-info-circle fa-3x", function (btn, maCarte) {
        info(maCarte);
    }, "", {position: "bottomright"});
    boutonInfo.button.classList.add(''bouton-info'');
    boutonInfo.addTo(maCarte);	

    var conteneur = L.Control.extend({
        options: {position: ''bottomright''}, 
        onAdd: function() {
            var boutonConteneur = L.DomUtil.create(''div'', ''button-container boutons-conteneur'');
            boutonConteneur.appendChild(boutonServiceVisu.button);
			//boutonConteneur.appendChild(boutonInfo.button);	
            return boutonConteneur;
        }
    });

    conteneurStreetView = new conteneur();
    maCarte.addControl(conteneurStreetView);

    var headerInfoDock = document.getElementById(''modernHeaderInfoDock'');
	    if (headerInfoDock) {
        var containerInfo = boutonInfo.button.parentNode;
        containerInfo.dataset.modernDocked = ''true'';
        //boutonInfo.button.classList.add(''modern-header-info-control'');
		var cssBoutonInfo = document.createElement(''link'');
        cssBoutonInfo.rel = ''stylesheet'';
        cssBoutonInfo.href = ''./nouvelle-ui-claude.css'';
        document.head.appendChild(cssBoutonInfo);
        boutonInfo.button.title = ''Informations'';
        headerInfoDock.innerHTML = '''';
        headerInfoDock.appendChild(containerInfo);
        // clic autour de la pastille : ouvre aussi les infos
        headerInfoDock.addEventListener(''click'', function(e) {
            if (e.target.closest(''.easy-button-button'')) return;
            boutonInfo.button.click();
        });
    }
}
	
	this.titre = function(){
		var ctrlTitre = L.control({position: "bottomleft"});		
		
		valeurTitre2  = ' || dateCouranteTitre || ';
		valeurTitre3  = ' || dateCouranteMinute || ';   
	    if (valeurTitre1 == "Surveillance du réseau - source CD30 - Waze") {	
	        valeurTitre = valeurTitre1 + valeurTitre3;
	    } else {
	        valeurTitre = valeurTitre1 + valeurTitre2;
	    }
		L.CtrlTitre = L.Control.extend ({
			onAdd : function () {				
				var divTitre = L.DomUtil.create("div", "titre infotitre"); 
				divTitre.innerHTML += valeurTitre;
				document.getElementById("ti").innerHTML = valeurTitre;		
				return divTitre;
			}
		});		
			L.ctrlTitre = function(options) {			  	
				return new L.CtrlTitre(options);
			}

			document.getElementById("ti").innerHTML = valeurTitre;
			var titreHeader = document.querySelector(''.modern-header h1'');
			if (titreHeader) titreHeader.innerHTML = valeurTitre;

			maCarte.on("browser-print-start", function(e){
				L.ctrlTitre({position: "topleft"}).addTo(e.printMap);
				setTimeout(function() {
					var contPrint = e.printMap.getContainer();
					var titrePrint = contPrint.querySelector(".infotitre, .titre");
					if (titrePrint && !contPrint.querySelector(".logo-titre-print")) {
						var logoTitre = document.createElement("img");
						logoTitre.className = "logo-titre-print";
						logoTitre.src = "/Ressources/API_JS/images/legard.jpg";
						logoTitre.style.cssText = "position:absolute;left:4px;top:10px;height:44px;z-index:10000;pointer-events:none;background:#fff;padding:3px;border-radius:5px;box-shadow:0 0 15px rgba(0,0,0,0.2);";
						contPrint.appendChild(logoTitre);
						titrePrint.style.marginLeft = "60px";
						// retour à la ligne anticipé
						titrePrint.style.setProperty("max-width", "280px", "important");	
					}
				}, 200);
			});
	}
		
this.ajouterLogo = function() {
    var self = this;
    var container = document.getElementById("modernLogosDock");

    function updateLogos() {
        if (!container) return;
        container.innerHTML = "";
        var icones = [
            {imgSource: "/Ressources/c3po-blanc.png", largeur: "66px", hauteur: "60px", imgTooltip: "Accueil si3p0", lienSite: "/", typeLien: "_self"},
            {imgSource: "/Ressources/backward-blanc.png", largeur: "42px", imgTooltip: "Page précedente", lienSite: "javascript:history.back()", typeLien: "_self"}
        ];
        
        if (valeurTitre1.endsWith("Waze")){
            icones.push({
                imgSource: "/Ressources/waze.png", 
                largeur: "68px", 
                imgTooltip: "Waze", 
                lienSite: "https://www.waze.com/fr/live-map?utm_source=waze_website&utm_campaign=waze_website&utm_medium=website_menu", 
                typeLien: "_blank"
            });
        }

        icones.forEach(function(icone) {
            var img = L.DomUtil.create("img", "leaflet-control-logos-img", container);
            img.src = icone.imgSource;
            img.style.width = icone.largeur;
            img.style.height = icone.hauteur;
            img.style.marginLeft = "0";
            img.title = icone.imgTooltip;
            img.onclick = function(e) {
                e.preventDefault();
                window.open(icone.lienSite, icone.typeLien);
            };
        });
    }
    
    updateLogos();
    maCarte.on("baselayerchange", updateLogos);
}

this.ajouterSwitch = function() {

    // switch de surlignage lignes au hover		
    var ToggleHoverOrangé = L.Control.extend({
        options: { position: ''bottomleft'' },
        onAdd: function (map) {
            var container = L.DomUtil.create(''div'', ''switch-control-container-discret'');            
			const titre = valeurTitre1.toLowerCase();
			if (
			    titre.includes(''fauchage'') ||
			    titre.includes(''curage'') ||
			    titre.endsWith(''référentiel routier'')
			) {
			    flagHoverSurlignage = true;
			}
            var switchBtn = L.DomUtil.create(''div'', ''leaflet-control-switch-discret'', container);   
			// On construit le bouton différemment selon que le flag est déjà actif ou non
            if (flagHoverSurlignage) {
                // Si actif : on ajoute la classe active et le texte ON
                switchBtn.classList.add(''switch-active-discret'');
                switchBtn.innerHTML = ''<span class="switch-text-discret">ON</span><div class="switch-handle-discret"></div>'';
            } else {
                // Sinon (défaut) : texte OFF
                switchBtn.innerHTML = ''<span class="switch-text-discret">OFF</span><div class="switch-handle-discret"></div>'';
            }
            
            // Le texte en deux lignes en dessous
            var label = L.DomUtil.create(''span'', ''switch-label-discret'', container);
            label.innerHTML = "SURLIGNER";

            L.DomEvent.disableClickPropagation(container);
            
            switchBtn.onclick = function() {
                flagHoverSurlignage = !flagHoverSurlignage;
                
                if (flagHoverSurlignage) {
                    this.classList.add(''switch-active-discret'');
                    this.querySelector(''.switch-text-discret'').innerHTML = ''ON'';
                } else {
                    this.classList.remove(''switch-active-discret'');
                    this.querySelector(''.switch-text-discret'').innerHTML = ''OFF'';
                }
            };

            return container;
        }
    });

    maCarte.addControl(new ToggleHoverOrangé());

}

this.rechercherJson = function(){	
    if (strRechJson !== "false") {
        var listeRecherches = strRechJson.split(";");
        
        listeRecherches.forEach(function(uneRecherche, index) {
            var tabRechJson = uneRecherche.split("|");		
            var numRechCouche = parseInt(tabRechJson[0]) - 1;	
			
            var coucheJson = tabCoucheMG[numRechCouche];
            var colRechJson = tabRechJson[1];	
            var libelleRechJson = tabRechJson[2];
			
			//console.log("tabRechJson: ",tabRechJson);
            
            var ctrlRechJson = new L.Control.Search({
                layer: coucheJson,
                propertyName: colRechJson,
                initial: false,
                firstTipSubmit: true,	
                buildTip: function(text) {				
                    return ''<a href="#"><b style="color: blue">'' + text + ''</b></a>'';
                },
                textPlaceholder: ''Rech. '' + libelleRechJson,
                marker: false,
                position: "topright",
                zoom: 16,
				filterData: function(text, records) {
					var saisie = text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
					var resultats = {};
					for (var cle in records) {
						var cleNormalisee = cle.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
						if (cleNormalisee.indexOf(saisie) !== -1) {
							resultats[cle] = records[cle];
						}
					}
					return resultats;
				},
                moveToLocation: function(latlng, title, maCarte) {
                    if (tabNettoyé[numRechCouche][0] === ''Point'') {
                        maCarte.setView(latlng, 16); 
                    } else {
                        var zoom = maCarte.getBoundsZoom(latlng.layer.getBounds());
                        maCarte.setView(latlng, zoom);
                    }
                }	
            });
            
 			ctrlRechJson.on("search:locationfound", function(e) {    
				// Calcul des features superposées AVANT le bindPopup - Sécurité au cas où le résultat trouvé est sans géométrie
				if (!e.layer.feature || !e.layer.feature.geometry) return; 
				var geoRef = JSON.stringify(e.layer.feature.geometry.coordinates);
				
				var featuresSuperposees = indexSpatial[geoRef] || [e.layer.feature];
				
				var estMulti = featuresSuperposees.length > 1;
				
                var estPoint = (tabNettoyé[numRechCouche][0] === ''Point'');
			    var monOffset = (estMulti && !estPoint) ? [200, -50] : [0, 0];
                var optionsPopup = {
                    maxWidth: estMulti ? 650 : 400,
                    minWidth: estMulti ? 250 : 125,
                    closeOnClick: false,
                    offset: monOffset
                };
				
				var contenuPopup = e.layer._popupOriginal || e.layer.getPopup().getContent();
				if (!e.layer._popupOriginal) {
					e.layer._popupOriginal = contenuPopup;
				}
                var btnId = ''btnExportRecherche_'';
				contenuPopup += ''<br><button id="'' + btnId + ''" style="margin-top:8px; padding:4px 8px; cursor:pointer;"><i class="fa-solid fa-arrow-up-from-bracket"></i>  Exporter Geojson</button>'';
				  
                e.layer.unbindPopup();
                e.layer.bindPopup(contenuPopup, optionsPopup);
                
                // Afficher uniquement le layer trouvé
                ctrlRechJson.showFeatureOnly(e.layer);
                e.layer.openPopup();
                
                var styleOrigine = null;
                if (tabNettoyé[numRechCouche][0] !== ''Point''){
                    styleOrigine = {
                        fillColor: e.layer.options.fillColor || e.layer.options.color,
                        color: e.layer.options.color
                    };
                    e.layer.setStyle({fillColor: "#3f0", color: "#0f0"});
                }
                
                e.layer.once(''popupclose'', function() {
                    if (styleOrigine) {
                        e.layer.setStyle(styleOrigine);
                    }
                    ctrlRechJson.hideFeatureOnly(e.layer);
                });				    
                
                setTimeout(function() {
                    var btn = document.getElementById(btnId);
                    if (btn) {
                        btn.onclick = function() {
                            // Si la liste calculée est vide, on arrête tout
                            if (featuresSuperposees.length === 0) {
                                alert("Erreur : Données introuvables à ces coordonnées.");
                                return;
                            }

                            var featuresAExporter = [];

                            if (estPoint) {
                                // POINT : On prend le PREMIER élément de la liste trouvée
                                featuresAExporter = [featuresSuperposees[0]];
                            } else {
                                // LIGNE : On garde toute la liste (superpositions incluses)
                                featuresAExporter = featuresSuperposees;
                            }
                            var coucheTemp = L.geoJSON({
                                type: "FeatureCollection",
                                features: featuresAExporter
                            });                            
                            var nomExport = e.text || libelleRechJson;                            
                            exportCouches(maCarte, ''GeoJSON'', coucheTemp, nomExport);
                        };
                    }
                }, 300);		
            });
            
            ctrlRechJson.addTo(maCarte);
            
            var container = ctrlRechJson.getContainer();
            var searchButton = container.querySelector(''.search-button'');
            if (searchButton) searchButton.title = "";	
            var isOpen = false;
            
            ajouterHoverEtClic(searchButton, {
                isVisible: function() { 
                    return container.classList.contains(''search-exp''); 
                },
                afficher: function() {
                    if (!isOpen) {
                        ctrlRechJson.expand();
                    }
                },
                masquer: function() {
                    if (!isOpen) {
                        ctrlRechJson.collapse();
                    }
                },
                onClose: function(callback) {
                    searchButton.addEventListener(''click'', function() {
                        isOpen = !isOpen;
                    });
                    ctrlRechJson.on(''search:collapsed'', function() {
                        isOpen = false;
                        callback();
                    });
                }
            });
        });
		}
	}
	// visu bâtiments 3D externalisée dans visuBati3D.js
	this.visuBatiments3D = function() { if (valeurTitre1.endsWith("3D")) { window.visuBati3D(maCarte, tabCoucheMetier, libelleCouche); } } 
	
	this.spiderfyPoints = function() {
	
		// popup spiderfy points superposés
		maCarte.on(''popupopen'', function(e) {
		    var content = e.popup.getContent();
		    if (content && content.indexOf(''popup-scroll'') !== -1) {
		        e.popup._container.classList.add(''popup-multi'');
		    }
		});

		const indicesCouchesPoint = [];
		for (let i = 0; i < tabCoucheMetier.length; i++) {
			if (tabCoucheMetier[i][0] && 
				tabCoucheMetier[i][0].features && 
				tabCoucheMetier[i][0].features.some(feature => 
					feature.geometry && feature.geometry.type === ''Point''
				)) {
				indicesCouchesPoint.push(i);
			}
		}	
			
		omsLegende = new OverlappingMarkerSpiderfier(maCarte, {
			keepSpiderfied: true,
			nearbyDistance: 5
		});
		omsCouches = new OverlappingMarkerSpiderfier(maCarte, {
			keepSpiderfied: true,
			nearbyDistance: 5
		});	
		// au regroupement, le plugin remet le zIndexOffset des icones a 0 : on restaure leur priorite memorisee
		function restaurerPrioritePoints(marqueursRegroupes) {
			marqueursRegroupes.forEach(function(marqueur) {
				if (marqueur.zIndexPriorite !== undefined) marqueur.setZIndexOffset(marqueur.zIndexPriorite);
			});
		}
		omsLegende.addListener("unspiderfy", restaurerPrioritePoints);
		omsCouches.addListener("unspiderfy", restaurerPrioritePoints);

		// Ajouter les marqueurs légende à omsLegende
		for (let i = 0; i < tabEltsMarkerLeg.length; i++) {
			omsLegende.addMarker(tabEltsMarkerLeg[i]);
		}		
		
		// stocker les couches points et verif tabCoucheMGPoint[i] 
		const couchesPoint = tabCoucheMetier.filter(couche => 
			couche[0] && couche[0].features && couche[0].features.some(feature => 
				feature.geometry && feature.geometry.type === ''Point''
			)
		);
		 
		function syncOmsAvecEtatCouche() {			
			// Nettoyage
			omsLegende.unspiderfy();
			omsCouches.unspiderfy();
			omsCouches.clearMarkers();

			indicesCouchesPoint.forEach(idx => {
				if (maCarte.hasLayer(tabCoucheMG[idx])) {
					tabCoucheMG[idx].eachLayer(function(layer) {
						if (layer instanceof L.Marker) {
							omsCouches.addMarker(layer);
						}
					});
				}
			});					
		}

		syncOmsAvecEtatCouche();

		// handler unique partagé au lieu de N handlers (1 par couche point) sur overlayadd/overlayremove
		const couchesPointAvecLayer = indicesCouchesPoint.map(idx => tabCoucheMG[idx]);
		const onToggleCouchePoint = (e) => {
			if (couchesPointAvecLayer.includes(e.layer)) {
				syncOmsAvecEtatCouche();
				setTimeout(() => maCarte.fire(''zoomend''), 100);
			}
		};
		maCarte.on(''overlayadd'', onToggleCouchePoint);
		maCarte.on(''overlayremove'', onToggleCouchePoint);
		
		
		maCarte.on(''zoomend'', function() {
			const zoomActuel = maCarte.getZoom();
			// Tooltips polygones masqués si zoom fort
			var containerCarte = maCarte.getContainer();
			if (zoomActuel > 14) {
				containerCarte.classList.add(''masquer-tooltips-polygones'');
			} else {
				containerCarte.classList.remove(''masquer-tooltips-polygones'');
			}
			// deploiement auto icones si zoom > 13
			if (zoomActuel >= 13) {
				const markersLeg = omsLegende.getMarkers();
				traiterSpiderfyAuto(omsLegende, markersLeg);				
				const markersCouches = omsCouches.getMarkers();
				traiterSpiderfyAuto(omsCouches, markersCouches);
			} else {
				omsLegende.unspiderfy();
				omsCouches.unspiderfy();
			}
		});

		function traiterSpiderfyAuto(omsInstance, markers) {
			const dejaTraites = new Set();
			const seuilDistanceSq = 1 * 1;
			
			markers.forEach(marker => {
				if (dejaTraites.has(marker) || !maCarte.hasLayer(marker)) return;
				
				const ptMarker = maCarte.latLngToLayerPoint(marker.getLatLng());
				let groupe = [];
				let autresMarkers = [];
				
				markers.forEach(m => {
					if (dejaTraites.has(m)) return;
					
					const ptM = maCarte.latLngToLayerPoint(m.getLatLng());
					const distSq = Math.pow(ptMarker.x - ptM.x, 2) + 
								  Math.pow(ptMarker.y - ptM.y, 2);
					
					if (distSq <= seuilDistanceSq) {
						groupe.push({ marker: m, markerPt: ptM });
						dejaTraites.add(m);
					} else {
						autresMarkers.push(m);
					}
				});
				
				if (groupe.length > 1) {
					omsInstance.spiderfy(groupe, autresMarkers);
				}
			});
		}
	}
	
}

function main() {
    carteLeaflet = new CarteLeaflet(carteId);	
	carteLeaflet.ajoutCoucheGeojson();	
	carteLeaflet.dessinerCarte();
	gererEtiquettesRD(maCarte);		
	carteLeaflet.spiderfyPoints();
    carteLeaflet.limiteAdmin(Gard);		
	carteLeaflet.coordGPS();
	carteLeaflet.zoomObjet(); 	
	carteLeaflet.recentrer();
	carteLeaflet.rechercherLieu();
	carteLeaflet.importFichier();
	carteLeaflet.exportCouches();
	window.modernDockExporter();
	window.modernDockFondsDePlan();
	window.modernDockDonneesMetier();
	carteLeaflet.afficherOutils();
	carteLeaflet.titre();
	carteLeaflet.ajouterLogo();	
	carteLeaflet.ajouterSwitch();	
	carteLeaflet.aide();		
	carteLeaflet.rechercherJson();
	carteLeaflet.visuEtInfo(); 
	carteLeaflet.visuBatiments3D();	
	if (valeurTitre1.includes("Surveillance du r")) carteLeaflet.widgetMeteo();
}
		
</script> 
<!-- export couches - dev CD30 -->
<script src="/Ressources/API_JS/modern UI/export-couches-2.js"></script>
<!-- génération shapes zippés -->
<script src="/Ressources/API_JS/librairies_cd30/shpwrite.js"></script>
<script src="/Ressources/API_JS/librairies_cd30/jszip.min.js"></script> 
'; 

begin
return partieDébut || versgeojson_n (_nom_vue) || partieCodeJS;
end;
$function$
;
