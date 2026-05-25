module CoversHelper
  def cover_card_for(projet)
    couleur = projet.couleur_domaine || "#6B7280"
    domaine = projet.domaine || "Projet"

    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 250" preserveAspectRatio="xMidYMid slice" class="w-full h-full">
        <rect width="400" height="250" fill="#{couleur}"/>

        <defs>
          <pattern id="cover-dots-#{projet.id}" x="0" y="0" width="20" height="20" patternUnits="userSpaceOnUse">
            <circle cx="10" cy="10" r="1.5" fill="#1A1410" opacity="0.15"/>
          </pattern>
        </defs>
        <rect width="400" height="250" fill="url(#cover-dots-#{projet.id})"/>

        <rect x="220" y="160" width="160" height="80" fill="#FFF6E9" stroke="#1A1410" stroke-width="3"/>
        <rect x="230" y="170" width="160" height="80" fill="#{couleur}" stroke="#1A1410" stroke-width="3"/>

        <text x="20" y="60" font-family="Archivo, sans-serif" font-weight="900" font-size="28" fill="#1A1410" text-transform="uppercase" letter-spacing="-1">
          #{ERB::Util.html_escape(domaine.upcase)}
        </text>

        <line x1="20" y1="80" x2="120" y2="80" stroke="#1A1410" stroke-width="4"/>

        <text x="20" y="220" font-family="JetBrains Mono, monospace" font-weight="700" font-size="11" fill="#1A1410" letter-spacing="1">
          ● LA LETTRE &amp; LE TERRITOIRE
        </text>
      </svg>
    SVG

    svg.html_safe
  end
end
