# frozen_string_literal: true

# Generates config/local_industry_pages/*.yml — run: ruby script/build_local_industry_yaml.rb

require "yaml"

CITIES = {
  "budaun" => "Budaun",
  "bareilly" => "Bareilly",
  "aligarh" => "Aligarh",
  "moradabad" => "Moradabad",
  "noida" => "Noida"
}.freeze

def other_slugs(city_slug)
  (CITIES.keys - [city_slug])
end

def interpolate(obj, city:)
  case obj
  when String
    format(obj, city: city)
  when Array
    obj.map { |item| interpolate(item, city: city) }
  when Hash
    obj.transform_values { |v| interpolate(v, city: city) }
  else
    obj
  end
end

def page(city_slug, industry_slug, attrs)
  city = CITIES[city_slug]
  interpolate(attrs, city: city).merge(
    "city_slug" => city_slug,
    "industry_slug" => industry_slug,
    "city" => city,
    "state" => "Uttar Pradesh",
    "related_city_slugs" => other_slugs(city_slug),
    "related_service_slugs" => %w[web-development website-development]
  )
end

def clinic_pages
  CITIES.keys.map do |slug|
    page(slug, "clinic-website", {
      "meta_title" => "Clinic Website Development in %{city} | Hospital & Doctor Website | Arqvexa",
      "meta_description" => "Clinic and hospital website development in %{city} — doctor profiles, appointments, departments, maps, WhatsApp enquiries and local SEO by Arqvexa.",
      "meta_keywords" => "clinic website %{city}, hospital website %{city}, doctor website design %{city}, clinic website development %{city}, medical clinic web design %{city}",
      "h1" => "Clinic & Hospital Website Development in %{city}",
      "intro" => "Patients in %{city} search online for doctors, timings and trusted clinics before they book. Arqvexa builds professional clinic and hospital websites — doctor profiles, services, appointment enquiry forms, maps and mobile-friendly UX — so your practice looks credible and is easy to reach.",
      "cta_label" => "Get a Clinic Website Quote in %{city}",
      "sections" => [
        {
          "heading" => "Why clinics in %{city} need a professional website",
          "body" => <<~HTML
            <p>A clinic website is your 24/7 reception desk: services, doctors, OPD hours, emergency numbers and directions — especially for families comparing options on mobile.</p>
            <p>We structure content for clarity and trust — qualifications, departments, facilities, insurance/cashless partners where applicable — without overcrowding the homepage.</p>
            <p>Projects are delivered remotely from Delhi NCR with staging demos; %{city} practices review on phones before launch.</p>
          HTML
        },
        {
          "heading" => "Features for doctors, polyclinics & small hospitals",
          "body" => <<~HTML
            <p>Typical pages include home, about, doctor listings, specialities, facilities, gallery, patient information, FAQ and contact. Enquiry forms capture name, phone and preferred slot — integrated with email or CRM when you need follow-up discipline.</p>
            <p>WhatsApp and click-to-call help desk staff handle burst enquiry periods. Optional bilingual (English/Hindi) sections support %{city} patients comfortably.</p>
            <p>For larger scopes we can plan appointment portals or EMR integration in phase two via our <a href="/web-development/#{slug}">web development in #{CITIES[slug]}</a> services.</p>
          HTML
        },
        {
          "heading" => "Local SEO for %{city} healthcare searches",
          "body" => <<~HTML
            <p>Unique metadata, headings and %{city}-specific copy help you target “clinic in %{city}”, speciality keywords and neighbourhood intent without duplicating pages across cities.</p>
            <p>We align website contact details with your Google Business Profile and add this URL to your sitemap — existing Arqvexa city pages stay unchanged; this is an additional focused landing page.</p>
          HTML
        },
        {
          "heading" => "Timeline, pricing & compliance-minded content",
          "body" => <<~HTML
            <p>Most clinic marketing sites follow our standard website process — often two to four weeks after content approval. Business websites start from ₹35,000; multi-branch hospitals are quoted after discovery.</p>
            <p>We avoid misleading medical claims; content is based on information you approve. Patient data features are scoped with privacy in mind.</p>
          HTML
        }
      ],
      "process" => [
        { "step" => "Discovery", "detail" => "Specialities, doctors, branches, languages and enquiry workflow in %{city}." },
        { "step" => "Design", "detail" => "Mobile layouts, trust sections, doctor cards and map integration." },
        { "step" => "Build & launch", "detail" => "SEO foundations, forms, SSL and handover training." }
      ],
      "benefits" => [
        "%{city}-focused clinic SEO landing page",
        "Doctor profiles and department structure",
        "WhatsApp and appointment enquiry flows",
        "Additive URL — no change to existing site pages",
        "Delhi NCR team, remote delivery"
      ],
      "faqs" => [
        {
          "question" => "Is this separate from your general web development page for %{city}?",
          "answer" => "<p>Yes. Our city hub covers all industries; this page focuses on clinics and hospitals with tailored copy and FAQs.</p>"
        },
        {
          "question" => "Can patients book appointments online?",
          "answer" => "<p>We can start with enquiry forms and WhatsApp, then add booking integrations when your process is ready.</p>"
        },
        {
          "question" => "Will this hurt our existing SEO?",
          "answer" => "<p>No. New canonical URLs, internal links from city hubs, and sitemap entries — no redirects on old pages.</p>"
        }
      ]
    })
  end
end

def school_pages
  CITIES.keys.map do |slug|
    page(slug, "school-website", {
      "meta_title" => "School Website Development in %{city} | Education & College Site | Arqvexa",
      "meta_description" => "School, college and coaching website development in %{city} — admissions info, notices, galleries, mobile design and SEO by Arqvexa.",
      "meta_keywords" => "school website %{city}, school website development %{city}, college website %{city}, education website design %{city}, coaching website %{city}",
      "h1" => "School & Education Website Development in %{city}",
      "intro" => "Parents and students in %{city} compare schools online before admissions — academics, facilities, fees process and contact paths. Arqvexa builds school, college and coaching websites with clear information architecture, notices, galleries and mobile UX that reflect your institution professionally.",
      "cta_label" => "Get a School Website Quote in %{city}",
      "sections" => [
        {
          "heading" => "Why schools in %{city} invest in a modern website",
          "body" => <<~HTML
            <p>Your website supports admissions seasons, board results, event photos and policy updates — reducing repetitive phone calls when information is easy to find.</p>
            <p>We design for parents on mobile: admissions steps, age criteria, transport, safety and leadership messages — structured for %{city} families and regional audiences.</p>
          HTML
        },
        {
          "heading" => "Website features for schools & colleges",
          "body" => <<~HTML
            <p>Academics, faculties, infrastructure, admissions, downloads (prospectus), gallery, news/notices, contact and location maps. Optional parent enquiry forms route to your admin email or spreadsheet.</p>
            <p>Larger institutions may add password-protected notice boards or alumni sections in later phases. See also <a href="/web-development/#{slug}">web development in #{CITIES[slug]}</a> for custom portals.</p>
          HTML
        },
        {
          "heading" => "SEO for education searches in %{city}",
          "body" => <<~HTML
            <p>Target “school in %{city}”, CBSE/ICSE/board keywords you choose, and programme-specific landing content with unique titles and FAQ schema on this page.</p>
            <p>Cross-links from Arqvexa service areas help discovery without keyword cannibalisation against your general city web page.</p>
          HTML
        },
        {
          "heading" => "Delivery & pricing",
          "body" => <<~HTML
            <p>Remote demos, staging reviews and documented handover. Typical marketing sites align with our website starting ranges; multi-campus scopes are quoted after discovery.</p>
          HTML
        }
      ],
      "process" => [
        { "step" => "Content planning", "detail" => "Admissions calendar, departments, downloads and languages for %{city}." },
        { "step" => "Design", "detail" => "Parent-friendly navigation and credible visual tone." },
        { "step" => "Launch", "detail" => "SEO, analytics basics and staff update guidance." }
      ],
      "benefits" => [
        "Education-focused %{city} landing page",
        "Admissions and notices structure",
        "Mobile-first for parent searches",
        "Preserves existing Arqvexa URLs",
        "Optional phase-two portals"
      ],
      "faqs" => [
        {
          "question" => "Do you build coaching institute websites in %{city}?",
          "answer" => "<p>Yes — coaching, colleges and training centres use the same structured approach with course and batch information.</p>"
        },
        {
          "question" => "Can teachers update notices themselves?",
          "answer" => "<p>We can scope a simple CMS or guided update process depending on your team’s comfort level.</p>"
        },
        {
          "question" => "How is this different from our main web development city page?",
          "answer" => "<p>This URL targets education keywords specifically; the city hub remains your general IT services entry point.</p>"
        }
      ]
    })
  end
end

def restaurant_pages
  CITIES.keys.map do |slug|
    page(slug, "restaurant-website", {
      "meta_title" => "Restaurant Website Development in %{city} | Cafe & Food Business Site | Arqvexa",
      "meta_description" => "Restaurant, cafe and food business website development in %{city} — menus, reservations, maps, WhatsApp orders and local SEO by Arqvexa.",
      "meta_keywords" => "restaurant website %{city}, cafe website %{city}, food website design %{city}, restaurant website development %{city}, hotel website %{city}",
      "h1" => "Restaurant & Cafe Website Development in %{city}",
      "intro" => "Diners in %{city} check menus, photos and location on their phones before they visit. Arqvexa builds restaurant, cafe and cloud-kitchen websites with appetising design, menu presentation, reservation or enquiry flows, maps and local SEO — so your food business converts hunger into footfall.",
      "cta_label" => "Get a Restaurant Website Quote in %{city}",
      "sections" => [
        {
          "heading" => "Bring your %{city} restaurant online properly",
          "body" => <<~HTML
            <p>Social profiles alone rarely show full menus, timings, parking and catering options. Your website is the place you control — brand colours, photography, specials and events.</p>
            <p>We optimise for mobile data speeds and thumb-friendly CTAs: call, WhatsApp, directions and table enquiry.</p>
          HTML
        },
        {
          "heading" => "Menus, reservations & delivery enquiries",
          "body" => <<~HTML
            <p>Digital menus by category (veg/non-veg), chef specials, gallery, about, reviews/testimonials and contact. Link to Swiggy/Zomato where you already operate, or capture catering enquiries via forms.</p>
            <p>Phase two can add online ordering only when operations support it — coordinated via <a href="/web-development/#{slug}">web development in #{CITIES[slug]}</a>.</p>
          HTML
        },
        {
          "heading" => "Local SEO for food searches in %{city}",
          "body" => <<~HTML
            <p>Rank for cuisine + %{city} intent with clean pages, schema-friendly markup and unique copy — not duplicate city spam.</p>
            <p>Internal links connect this industry page and your general city web hub for users and search engines.</p>
          HTML
        },
        {
          "heading" => "Why Arqvexa",
          "body" => <<~HTML
            <p>Delhi NCR design and engineering, remote staging reviews, and honest timelines. Restaurant sites often launch in weeks when photos and menu copy are ready.</p>
          HTML
        }
      ],
      "process" => [
        { "step" => "Brand & menu intake", "detail" => "Cuisine, outlets, hours and enquiry channels in %{city}." },
        { "step" => "Design", "detail" => "Visual menu layout and photography placement." },
        { "step" => "Go-live", "detail" => "Maps, SEO, WhatsApp CTAs and staff handover." }
      ],
      "benefits" => [
        "Food-business %{city} SEO page",
        "Menu and gallery focused UX",
        "WhatsApp, call and map conversions",
        "No impact on existing indexed URLs",
        "Expandable to ordering later"
      ],
      "faqs" => [
        {
          "question" => "Do you integrate Swiggy or Zomato?",
          "answer" => "<p>We link to your existing listings; deep API integrations are scoped separately if needed.</p>"
        },
        {
          "question" => "Can you help with food photography?",
          "answer" => "<p>We layout and optimise images you provide; shoot referrals can be discussed for %{city} if required.</p>"
        },
        {
          "question" => "Will a new restaurant page affect our current SEO?",
          "answer" => "<p>No — additive pages with their own canonical tags and sitemap entries.</p>"
        }
      ]
    })
  end
end

out_dir = File.expand_path("../config/local_industry_pages", __dir__)
Dir.mkdir(out_dir) unless Dir.exist?(out_dir)

{
  "clinic.yml" => clinic_pages,
  "school.yml" => school_pages,
  "restaurant.yml" => restaurant_pages
}.each do |filename, pages|
  path = File.join(out_dir, filename)
  File.write(path, { "pages" => pages }.to_yaml)
  puts "Wrote #{path} (#{pages.size} pages)"
end