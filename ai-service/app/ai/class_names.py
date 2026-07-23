from dataclasses import dataclass


@dataclass(frozen=True)
class DiseaseClass:
    name: str
    description: str
    treatment: str


DISEASE_CLASSES: tuple[DiseaseClass, ...] = (
    DiseaseClass(
        name='Tomate saine',
        description='Aucun symptome majeur n est detecte sur l image analysee.',
        treatment='Continuer la surveillance, maintenir une irrigation reguliere et eviter les exces d humidite.',
    ),
    DiseaseClass(
        name='Mildiou de la tomate',
        description='Des taches irregulieres et un jaunissement des feuilles peuvent indiquer une infection fongique.',
        treatment='Retirer les feuilles atteintes, ameliorer l aeration et appliquer un fongicide adapte si necessaire.',
    ),
    DiseaseClass(
        name='Alternariose',
        description='Des taches brunes concentriques peuvent signaler une alternariose en conditions chaudes et humides.',
        treatment='Supprimer les parties atteintes, eviter les projections d eau et renforcer la rotation des cultures.',
    ),
    DiseaseClass(
        name='Oidium',
        description='Un depot poudreux blanchatre sur les feuilles est compatible avec une infection d oidium.',
        treatment='Espacer les plants, reduire l humidite persistante et appliquer un traitement antifongique adapte.',
    ),
    DiseaseClass(
        name='Stress hydrique',
        description='Un dessechement foliaire peut indiquer un stress hydrique plutot qu une maladie infectieuse.',
        treatment='Verifier l humidite du sol, ajuster l irrigation et ajouter un paillage pour limiter l evaporation.',
    ),
    DiseaseClass(
        name='Tache bacterienne de la tomate',
        description='Des petites lesions sombres et angulaires peuvent indiquer une tache bacterienne.',
        treatment='Retirer les feuilles touchees, eviter l arrosage sur feuillage et utiliser des plants certifies.',
    ),
    DiseaseClass(
        name='Moisissure des feuilles de tomate',
        description='Un jaunissement et une moisissure sous les feuilles peuvent correspondre a la leaf mold.',
        treatment='Augmenter l aeration, reduire l humidite sous abri et retirer les feuilles fortement atteintes.',
    ),
    DiseaseClass(
        name='Septoriose de la tomate',
        description='De nombreuses petites taches rondes avec centre clair sont compatibles avec la septoriose.',
        treatment='Eliminer les residus infectes, pailler le sol et appliquer un fongicide preventif si necessaire.',
    ),
    DiseaseClass(
        name='Acariens tetranyques',
        description='Un aspect mouchete et un jaunissement progressif peuvent signaler des spider mites.',
        treatment='Doucher le feuillage, augmenter l humidite locale et employer une lutte biologique ou acaricide adapte.',
    ),
    DiseaseClass(
        name='Tache cible de la tomate',
        description='Des lesions circulaires avec anneaux concentriques peuvent indiquer la target spot.',
        treatment='Retirer les feuilles malades, ameliorer la circulation d air et eviter les eclaboussures.',
    ),
    DiseaseClass(
        name='Virus des feuilles jaunes en cuillere',
        description='Un enroulement des feuilles avec jaunissement peut indiquer le Tomato Yellow Leaf Curl Virus.',
        treatment='Controler les aleurodes, supprimer les plants tres atteints et utiliser des varietes resistantes.',
    ),
    DiseaseClass(
        name='Virus de la mosaique de la tomate',
        description='Des motifs de mosaique vert clair et fonce peuvent indiquer le Tomato mosaic virus.',
        treatment='Desinfecter les outils, eviter la manipulation des plants sains apres plants infectes et retirer les sujets atteints.',
    ),
)


def get_disease_class(index: int) -> DiseaseClass:
    if not DISEASE_CLASSES:
        raise ValueError('No disease classes configured')

    return DISEASE_CLASSES[index % len(DISEASE_CLASSES)]


def get_disease_class_by_name(class_name: str) -> DiseaseClass:
    normalized_name = class_name.lower()

    if 'healthy' in normalized_name:
        return DISEASE_CLASSES[0]

    if 'bacterial_spot' in normalized_name:
        return DISEASE_CLASSES[5]

    if 'late_blight' in normalized_name:
        return DISEASE_CLASSES[1]

    if 'early_blight' in normalized_name:
        return DISEASE_CLASSES[2]

    if 'leaf_mold' in normalized_name:
        return DISEASE_CLASSES[6]

    if 'septoria_leaf_spot' in normalized_name:
        return DISEASE_CLASSES[7]

    if 'spider_mites' in normalized_name:
        return DISEASE_CLASSES[8]

    if 'target_spot' in normalized_name:
        return DISEASE_CLASSES[9]

    if 'yellow_leaf_curl_virus' in normalized_name:
        return DISEASE_CLASSES[10]

    if 'tomato_mosaic_virus' in normalized_name:
        return DISEASE_CLASSES[11]

    for disease_class in DISEASE_CLASSES:
        if disease_class.name.lower() == normalized_name:
            return disease_class

    return DiseaseClass(
        name=class_name.replace('___', ' - ').replace('_', ' '),
        description='Le modele a detecte cette classe, mais aucun texte metier detaille n est encore configure.',
        treatment='Verifier visuellement la plante et consulter un agronome avant toute intervention.',
    )
