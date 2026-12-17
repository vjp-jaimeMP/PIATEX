
#!/bin/bash

# Instalar y configurar automáticamente el diario de NovaHarvest.
set -eu

# Comprobar que el script se ejecuta desde la raíz del proyecto.
if [ ! -f .env ]; then
    echo "Error: no se encuentra el archivo .env"
    exit 1
fi

# Leer las variables necesarias del archivo .env.
get_env() {
    valor=$(grep -m1 "^$1=" .env | cut -d= -f2- || true)

    if [ -z "$valor" ]; then
        echo "Error: falta la variable $1 en .env"
        exit 1
    fi

    printf '%s' "$valor"
}

WP_URL=$(get_env WP_URL)
WP_TITLE=$(get_env WP_TITLE)
WP_ADMIN_USER=$(get_env WP_ADMIN_USER)
WP_ADMIN_PASS=$(get_env WP_ADMIN_PASS)
WP_ADMIN_EMAIL=$(get_env WP_ADMIN_EMAIL)

# Ejecutar los comandos de WordPress mediante WP-CLI.
wp() {
    docker compose run --rm -T wpcli wp "$@"
}

# Comprobar si WordPress ya está instalado.
if wp core is-installed >/dev/null 2>&1; then
    PRIMERA_INSTALACION=0
    echo "WordPress ya está instalado."
else
    PRIMERA_INSTALACION=1
    echo "Instalando WordPress..."

    wp core install \
        --url="$WP_URL" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASS" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --locale=es_ES \
        --skip-email
fi

# Configurar el idioma y los ajustes generales.
wp language core install es_ES --activate
wp option update blogname "$WP_TITLE"
wp option update blogdescription "Excedentes del Valle del Jerte, sin desperdicio"
wp option update timezone_string "Europe/Madrid"
wp option update date_format 'j \d\e F \d\e Y'
wp option update time_format "H:i"
wp option update start_of_week 1
wp option update blog_public 0
wp option update comment_moderation 1
wp option update default_pingback_flag 0
wp option update default_ping_status closed
wp option update ping_sites ""
wp option update users_can_register 0

# Configurar los enlaces permanentes.
wp rewrite structure '/%postname%/'

# Instalar y activar el tema principal.
if ! wp theme is-installed twentytwentyfive; then
    wp theme install twentytwentyfive
fi

wp theme activate twentytwentyfive

# Eliminar los demás temas instalados.
for tema in $(wp theme list --field=name); do
    if [ "$tema" != "twentytwentyfive" ]; then
        wp theme delete "$tema"
    fi
done

# Eliminar los plugins de ejemplo.
for plugin in akismet hello-dolly; do
    if wp plugin is-installed "$plugin" >/dev/null 2>&1; then
        wp plugin deactivate "$plugin" || true
        wp plugin delete "$plugin"
    fi
done

# Crear el contenido solamente durante la primera instalación.
if [ "$PRIMERA_INSTALACION" -eq 1 ]; then

    # Eliminar las entradas y páginas de ejemplo.
    for id in $(wp post list --post_type=post --format=ids); do
        titulo=$(wp post get "$id" --field=post_title)

        if [ "$titulo" = "¡Hola, mundo!" ] || [ "$titulo" = "Hello world!" ]; then
            wp post delete "$id" --force
        fi
    done

    for id in $(wp post list --post_type=page --format=ids); do
        titulo=$(wp post get "$id" --field=post_title)

        if [ "$titulo" = "Página de ejemplo" ] || [ "$titulo" = "Sample Page" ]; then
            wp post delete "$id" --force
        fi
    done

    # Crear las categorías del diario.
    wp term create category "Noticias" --slug=noticias
    wp term create category "Recetas" --slug=recetas
    wp term create category "Productores" --slug=productores

    # Obtener los identificadores de las categorías.
    ID_NOTICIAS=$(wp term get category noticias --by=slug --field=term_id)
    ID_RECETAS=$(wp term get category recetas --by=slug --field=term_id)
    ID_PRODUCTORES=$(wp term get category productores --by=slug --field=term_id)

    # Crear la página Quiénes somos.
    wp post create \
        --post_type=page \
        --post_status=publish \
        --post_title="Quiénes somos" \
        --post_name=quienes-somos \
        --post_content="NovaHarvest es una cooperativa del Valle del Jerte dedicada al aprovechamiento de los excedentes agrícolas. Trabajamos junto a los productores locales para reducir el desperdicio alimentario. Nuestro objetivo es dar una segunda oportunidad a los productos de nuestra tierra."

    # Crear las entradas del diario.
    wp post create \
        --post_type=post \
        --post_status=publish \
        --post_title="Arranca la campaña de la cereza" \
        --post_name=arranca-la-campana-de-la-cereza \
        --post_category="$ID_NOTICIAS" \
        --post_content="Comienza una nueva campaña de la cereza en el Valle del Jerte. Los productores locales ya preparan sus cosechas para ofrecer fruta de calidad."

    wp post create \
        --post_type=post \
        --post_status=publish \
        --post_title="Mermelada de cereza para aprovechar la fruta madura" \
        --post_name=mermelada-de-cereza \
        --post_category="$ID_RECETAS" \
        --post_content="La fruta madura que no se comercializa puede aprovecharse preparando una deliciosa mermelada. Es una forma sencilla de reducir el desperdicio y disfrutar de las cerezas."

    wp post create \
        --post_type=post \
        --post_status=publish \
        --post_title="Huerta Los Castaños: tres generaciones en Cabezuela" \
        --post_name=huerta-los-castanos \
        --post_category="$ID_PRODUCTORES" \
        --post_content="Huerta Los Castaños es un proyecto familiar de Cabezuela del Valle. Tres generaciones han trabajado sus tierras manteniendo la tradición agrícola de la zona."

fi

echo "Configuración de WordPress completada."
