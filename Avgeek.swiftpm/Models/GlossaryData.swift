import Foundation

// MARK: - Glossary Category

// Groups aviation terms into logical sections for the glossary view
enum GlossaryCategory: String, CaseIterable, Identifiable {
    case core = "ATC & Flight Rules"
    case navigation = "Navigation"
    case weather = "Weather"
    case aircraft = "Aircraft Operations"
    case airport = "Airport & Ground"
    case safety = "Safety & Procedures"

    var id: String { rawValue }
}

// MARK: - Glossary Entry

// A single aviation abbreviation with its full name and plain-English description
struct GlossaryEntry: Identifiable {
    let id = UUID()
    let shortForm: String
    let longForm: String
    let description: String
    let category: GlossaryCategory
}

// MARK: - Glossary Data Manager

struct GlossaryDataManager {

    // Complete list of aviation codes and terms used throughout the app
    static let allCodes: [GlossaryEntry] = [

        GlossaryEntry(shortForm: "ATC", longForm: "Air Traffic Control", description: "Service that manages aircraft movement for safety.", category: .core),
        GlossaryEntry(shortForm: "ATIS", longForm: "Automatic Terminal Information Service", description: "Continuous broadcast of airport information including weather, active runways, and NOTAMs.", category: .core),
        GlossaryEntry(shortForm: "VFR", longForm: "Visual Flight Rules", description: "Flying using outside visual references under good weather conditions.", category: .core),
        GlossaryEntry(shortForm: "IFR", longForm: "Instrument Flight Rules", description: "Flying using cockpit instruments, typically in poor visibility or cloud.", category: .core),
        GlossaryEntry(shortForm: "FIR", longForm: "Flight Information Region", description: "Airspace with flight information and alerting services provided by ATC.", category: .core),
        GlossaryEntry(shortForm: "CTR", longForm: "Control Zone", description: "Controlled airspace extending upward from the surface around an airport.", category: .core),
        GlossaryEntry(shortForm: "FL", longForm: "Flight Level", description: "Standard altitude expressed in hundreds of feet based on standard pressure (1013.25 hPa).", category: .core),
        GlossaryEntry(shortForm: "HDG", longForm: "Heading", description: "Direction the aircraft nose is pointing, measured in degrees from north.", category: .core),
        GlossaryEntry(shortForm: "ETA", longForm: "Estimated Time of Arrival", description: "Expected time the aircraft will arrive at its destination.", category: .core),
        GlossaryEntry(shortForm: "CTOT", longForm: "Calculated Takeoff Time", description: "Assigned takeoff slot time issued by flow control to manage congestion.", category: .core),
        GlossaryEntry(shortForm: "CTA", longForm: "Control Area", description: "Controlled airspace extending upward from a specified altitude above the earth's surface.", category: .core),
        GlossaryEntry(shortForm: "TMA", longForm: "Terminal Manoeuvring Area", description: "Controlled airspace established at the confluence of ATS routes around major airports.", category: .core),
        GlossaryEntry(shortForm: "UIR", longForm: "Upper Information Region", description: "Upper airspace where a single authority provides flight information service.", category: .core),
        GlossaryEntry(shortForm: "MVFR", longForm: "Marginal Visual Flight Rules", description: "Weather conditions on the boundary between VFR and IFR.", category: .core),
        GlossaryEntry(shortForm: "SVFR", longForm: "Special VFR", description: "ATC clearance for VFR flight in weather conditions below standard VFR minima.", category: .core),
        GlossaryEntry(shortForm: "ETD", longForm: "Estimated Time of Departure", description: "Expected time an aircraft will depart from the gate or runway.", category: .core),
        GlossaryEntry(shortForm: "ETO", longForm: "Estimated Time Over", description: "Expected time an aircraft will pass over a specific waypoint.", category: .core),
        GlossaryEntry(shortForm: "ATO", longForm: "Actual Time Over", description: "Actual time an aircraft passed over a specific waypoint.", category: .core),
        GlossaryEntry(shortForm: "ATA", longForm: "Actual Time of Arrival", description: "Actual recorded time an aircraft arrived at its destination.", category: .core),
        GlossaryEntry(shortForm: "RVSM", longForm: "Reduced Vertical Separation Minima", description: "Reduces vertical separation from 2,000 ft to 1,000 ft between FL290 and FL410.", category: .core),
        GlossaryEntry(shortForm: "OCA", longForm: "Oceanic Control Area", description: "Controlled airspace over oceans managed by specific area control centers.", category: .core),
        GlossaryEntry(shortForm: "ADIZ", longForm: "Air Defense Identification Zone", description: "Airspace where aircraft must identify themselves to national authorities.", category: .core),
        GlossaryEntry(shortForm: "AFIS", longForm: "Aerodrome Flight Information Service", description: "Non-ATC service providing information at smaller aerodromes.", category: .core),

        GlossaryEntry(shortForm: "VOR", longForm: "VHF Omnidirectional Range", description: "Short-range radio navigation system providing bearing information from the station.", category: .navigation),
        GlossaryEntry(shortForm: "DME", longForm: "Distance Measuring Equipment", description: "Radio navigation technology that measures slant range distance from a ground station.", category: .navigation),
        GlossaryEntry(shortForm: "NDB", longForm: "Non-Directional Beacon", description: "Ground-based radio transmitter used with an ADF receiver for navigation.", category: .navigation),
        GlossaryEntry(shortForm: "ILS", longForm: "Instrument Landing System", description: "Precision approach aid providing lateral and vertical guidance to the runway.", category: .navigation),
        GlossaryEntry(shortForm: "LOC", longForm: "Localizer", description: "Component of ILS providing lateral (left/right) guidance for approach.", category: .navigation),
        GlossaryEntry(shortForm: "GS", longForm: "Glide Slope", description: "Component of ILS providing vertical guidance during approach, typically 3°.", category: .navigation),
        GlossaryEntry(shortForm: "RNAV", longForm: "Area Navigation", description: "Navigation method allowing aircraft to fly any desired path within range of navaids.", category: .navigation),
        GlossaryEntry(shortForm: "GPS", longForm: "Global Positioning System", description: "Satellite-based navigation system providing precise position worldwide.", category: .navigation),
        GlossaryEntry(shortForm: "SID", longForm: "Standard Instrument Departure", description: "Published departure route from an airport that simplifies ATC clearances.", category: .navigation),
        GlossaryEntry(shortForm: "STAR", longForm: "Standard Terminal Arrival Route", description: "Published arrival route guiding aircraft from en-route to the approach phase.", category: .navigation),
        GlossaryEntry(shortForm: "RNP", longForm: "Required Navigation Performance", description: "Navigation specification that includes a requirement for onboard performance monitoring.", category: .navigation),
        GlossaryEntry(shortForm: "FMS", longForm: "Flight Management System", description: "Specialized computer that automates in-flight tasks including navigation.", category: .navigation),
        GlossaryEntry(shortForm: "INS", longForm: "Inertial Navigation System", description: "Self-contained navigation system using accelerometers and gyroscopes.", category: .navigation),
        GlossaryEntry(shortForm: "ADF", longForm: "Automatic Direction Finder", description: "Radio navigation instrument that automatically points to an NDB station.", category: .navigation),
        GlossaryEntry(shortForm: "VORTAC", longForm: "VOR and TACAN Combined", description: "Combined VOR and TACAN station providing bearing and distance information.", category: .navigation),
        GlossaryEntry(shortForm: "TACAN", longForm: "Tactical Air Navigation", description: "Military ultra-high frequency navigation system providing bearing and distance.", category: .navigation),
        GlossaryEntry(shortForm: "IAF", longForm: "Initial Approach Fix", description: "Fix that begins the initial approach segment of an instrument approach.", category: .navigation),
        GlossaryEntry(shortForm: "FAF", longForm: "Final Approach Fix", description: "Fix from which the final approach to a runway is initiated.", category: .navigation),
        GlossaryEntry(shortForm: "MAP", longForm: "Missed Approach Point", description: "Point in an instrument approach at which a missed approach must be executed.", category: .navigation),
        GlossaryEntry(shortForm: "DA", longForm: "Decision Altitude", description: "Altitude at which a missed approach must be initiated if the runway is not in sight.", category: .navigation),
        GlossaryEntry(shortForm: "MDA", longForm: "Minimum Descent Altitude", description: "Lowest altitude a pilot may descend to on a non-precision approach.", category: .navigation),
        GlossaryEntry(shortForm: "DH", longForm: "Decision Height", description: "Height above touchdown at which a go-around must be initiated if no visual reference.", category: .navigation),
        GlossaryEntry(shortForm: "GBAS", longForm: "Ground-Based Augmentation System", description: "Local area differential GPS augmentation system for precision approaches.", category: .navigation),
        GlossaryEntry(shortForm: "SBAS", longForm: "Satellite-Based Augmentation System", description: "Wide-area GPS augmentation system improving accuracy and integrity.", category: .navigation),
        GlossaryEntry(shortForm: "LDA", longForm: "Localizer-type Directional Aid", description: "Instrument approach aid similar to ILS localizer but not aligned with runway.", category: .navigation),
        GlossaryEntry(shortForm: "WPT", longForm: "Waypoint", description: "Defined geographical position used for navigation or route definition.", category: .navigation),
        GlossaryEntry(shortForm: "MORA", longForm: "Minimum Off-Route Altitude", description: "Provides obstruction clearance within 10 NM of the route centerline.", category: .navigation),

        GlossaryEntry(shortForm: "METAR", longForm: "Meteorological Aerodrome Report", description: "Routine weather observation at an airport, issued hourly or half-hourly.", category: .weather),
        GlossaryEntry(shortForm: "TAF", longForm: "Terminal Aerodrome Forecast", description: "Weather forecast for a 5 NM radius around an airport, usually valid 24–30 hours.", category: .weather),
        GlossaryEntry(shortForm: "SIGMET", longForm: "Significant Meteorological Information", description: "Advisory of weather hazardous to all aircraft: severe turbulence, icing, volcanic ash, etc.", category: .weather),
        GlossaryEntry(shortForm: "AIRMET", longForm: "Airmen's Meteorological Information", description: "Advisory of moderate weather hazards primarily for light aircraft.", category: .weather),
        GlossaryEntry(shortForm: "QNH", longForm: "Altimeter Setting (QNH)", description: "Altimeter subscale setting giving altitude above mean sea level.", category: .weather),
        GlossaryEntry(shortForm: "QFE", longForm: "Field Elevation Pressure", description: "Pressure setting causing altimeter to read zero at the aerodrome.", category: .weather),
        GlossaryEntry(shortForm: "QNE", longForm: "Standard Pressure Setting", description: "Standard pressure of 1013.25 hPa used above the transition altitude.", category: .weather),
        GlossaryEntry(shortForm: "RVR", longForm: "Runway Visual Range", description: "Distance over which a pilot can see runway surface markings from the touchdown zone.", category: .weather),
        GlossaryEntry(shortForm: "CB", longForm: "Cumulonimbus", description: "Towering thunderstorm cloud associated with severe turbulence, icing, and lightning.", category: .weather),
        GlossaryEntry(shortForm: "WX", longForm: "Weather", description: "General abbreviation for meteorological conditions.", category: .weather),
        GlossaryEntry(shortForm: "OVC", longForm: "Overcast", description: "Sky cover of 8 oktas (8/8) — sky completely covered.", category: .weather),
        GlossaryEntry(shortForm: "BKN", longForm: "Broken", description: "Sky cover of 5 to 7 oktas — more than half the sky covered.", category: .weather),
        GlossaryEntry(shortForm: "SCT", longForm: "Scattered", description: "Sky cover of 3 to 4 oktas — less than half the sky covered.", category: .weather),
        GlossaryEntry(shortForm: "FEW", longForm: "Few", description: "Sky cover of 1 to 2 oktas — small fraction of sky covered.", category: .weather),
        GlossaryEntry(shortForm: "SKC", longForm: "Sky Clear", description: "No cloud reported at any level.", category: .weather),
        GlossaryEntry(shortForm: "CAVOK", longForm: "Ceiling and Visibility OK", description: "Visibility ≥10 km, no cloud below 5,000 ft, no CB, no significant weather.", category: .weather),
        GlossaryEntry(shortForm: "SPECI", longForm: "Special Meteorological Report", description: "Non-routine METAR issued when weather conditions change significantly.", category: .weather),
        GlossaryEntry(shortForm: "PIREP", longForm: "Pilot Report", description: "In-flight weather report made by a pilot to ATC or a weather service.", category: .weather),
        GlossaryEntry(shortForm: "TURB", longForm: "Turbulence", description: "Irregular atmospheric motion causing aircraft to experience bumps and jolts.", category: .weather),
        GlossaryEntry(shortForm: "ICE", longForm: "Icing", description: "Accumulation of ice on aircraft surfaces, reducing lift and increasing drag.", category: .weather),
        GlossaryEntry(shortForm: "LLWS", longForm: "Low-Level Wind Shear", description: "Sudden change in wind speed or direction at low altitude, hazardous during approach.", category: .weather),
        GlossaryEntry(shortForm: "TS", longForm: "Thunderstorm", description: "Meteorological phenomenon with lightning and associated weather.", category: .weather),
        GlossaryEntry(shortForm: "FG", longForm: "Fog", description: "Visibility reduced to below 1,000 m by suspended water droplets.", category: .weather),
        GlossaryEntry(shortForm: "RA", longForm: "Rain", description: "Precipitation in the form of liquid water drops.", category: .weather),
        GlossaryEntry(shortForm: "SN", longForm: "Snow", description: "Frozen precipitation in the form of ice crystals.", category: .weather),
        GlossaryEntry(shortForm: "GR", longForm: "Hail", description: "Precipitation of balls or irregular lumps of ice.", category: .weather),
        GlossaryEntry(shortForm: "VOLMET", longForm: "Meteorological Information for Aircraft in Flight", description: "Routine broadcast of meteorological reports for specific airports.", category: .weather),

        GlossaryEntry(shortForm: "A/C", longForm: "Aircraft", description: "Any machine capable of atmospheric flight.", category: .aircraft),
        GlossaryEntry(shortForm: "MTOW", longForm: "Maximum Takeoff Weight", description: "Maximum certified weight at which an aircraft may take off.", category: .aircraft),
        GlossaryEntry(shortForm: "MLW", longForm: "Maximum Landing Weight", description: "Maximum certified weight at which an aircraft may land.", category: .aircraft),
        GlossaryEntry(shortForm: "FOB", longForm: "Fuel On Board", description: "Total fuel quantity carried by the aircraft at a given time.", category: .aircraft),
        GlossaryEntry(shortForm: "TCAS", longForm: "Traffic Collision Avoidance System", description: "Airborne system that warns pilots of other aircraft and advises avoidance manoeuvres.", category: .aircraft),
        GlossaryEntry(shortForm: "PAX", longForm: "Passengers", description: "People carried on board an aircraft (not crew).", category: .aircraft),
        GlossaryEntry(shortForm: "V1", longForm: "Takeoff Decision Speed", description: "Speed beyond which the takeoff must continue even if an engine fails.", category: .aircraft),
        GlossaryEntry(shortForm: "VR", longForm: "Rotation Speed", description: "Speed at which the pilot pulls back to rotate the aircraft for liftoff.", category: .aircraft),
        GlossaryEntry(shortForm: "V2", longForm: "Takeoff Safety Speed", description: "Minimum safe climb speed with one engine inoperative after takeoff.", category: .aircraft),
        GlossaryEntry(shortForm: "Vref", longForm: "Reference Landing Speed", description: "Target approach speed used for landing calculations, based on weight.", category: .aircraft),
        GlossaryEntry(shortForm: "Vapp", longForm: "Approach Speed", description: "Speed flown during final approach to landing.", category: .aircraft),
        GlossaryEntry(shortForm: "MMO", longForm: "Maximum Operating Mach Number", description: "Maximum speed in terms of Mach number that an aircraft is certified to fly.", category: .aircraft),
        GlossaryEntry(shortForm: "VMO", longForm: "Maximum Operating Speed", description: "Maximum speed expressed in knots indicated airspeed for normal operations.", category: .aircraft),
        GlossaryEntry(shortForm: "IAS", longForm: "Indicated Airspeed", description: "Airspeed shown on the cockpit airspeed indicator.", category: .aircraft),
        GlossaryEntry(shortForm: "TAS", longForm: "True Airspeed", description: "Actual speed of aircraft relative to the air mass, corrected for altitude and temperature.", category: .aircraft),
        GlossaryEntry(shortForm: "GS", longForm: "Ground Speed", description: "Speed of aircraft relative to the ground, affected by wind.", category: .aircraft),
        GlossaryEntry(shortForm: "CAS", longForm: "Calibrated Airspeed", description: "IAS corrected for instrument and position errors.", category: .aircraft),
        GlossaryEntry(shortForm: "EAS", longForm: "Equivalent Airspeed", description: "CAS corrected for compressibility effects of air.", category: .aircraft),
        GlossaryEntry(shortForm: "OEI", longForm: "One Engine Inoperative", description: "Operating condition where one engine has failed or been shut down.", category: .aircraft),
        GlossaryEntry(shortForm: "MEL", longForm: "Minimum Equipment List", description: "List of equipment that may be inoperative while aircraft remains airworthy.", category: .aircraft),
        GlossaryEntry(shortForm: "CDL", longForm: "Configuration Deviation List", description: "List of external parts that may be missing for dispatch.", category: .aircraft),
        GlossaryEntry(shortForm: "APU", longForm: "Auxiliary Power Unit", description: "Small turbine providing electrical and pneumatic power on the ground.", category: .aircraft),
        GlossaryEntry(shortForm: "FDR", longForm: "Flight Data Recorder", description: "Device recording flight parameters used in accident investigation.", category: .aircraft),
        GlossaryEntry(shortForm: "CVR", longForm: "Cockpit Voice Recorder", description: "Device recording cockpit audio used in accident investigation.", category: .aircraft),
        GlossaryEntry(shortForm: "SELCAL", longForm: "Selective Calling System", description: "System alerting flight crew of incoming HF radio calls without monitoring.", category: .aircraft),
        GlossaryEntry(shortForm: "ACARS", longForm: "Aircraft Communications Addressing and Reporting System", description: "Digital data link for transmitting messages between aircraft and ground stations.", category: .aircraft),
        GlossaryEntry(shortForm: "ADS-B", longForm: "Automatic Dependent Surveillance – Broadcast", description: "Surveillance system where aircraft broadcast position, altitude, and speed automatically.", category: .aircraft),
        GlossaryEntry(shortForm: "GPWS", longForm: "Ground Proximity Warning System", description: "System warning pilots when aircraft is in dangerous proximity to terrain.", category: .aircraft),
        GlossaryEntry(shortForm: "TAWS", longForm: "Terrain Awareness and Warning System", description: "Enhanced GPWS using GPS and terrain database to provide earlier warnings.", category: .aircraft),
        GlossaryEntry(shortForm: "SSR", longForm: "Secondary Surveillance Radar", description: "Radar system that interrogates aircraft transponders for identification and altitude.", category: .aircraft),
        GlossaryEntry(shortForm: "XPDR", longForm: "Transponder", description: "Aircraft radio transmitter-receiver that responds to SSR interrogations.", category: .aircraft),

        GlossaryEntry(shortForm: "NOTAM", longForm: "Notice to Airmen", description: "Notice containing information about aeronautical facilities, services, or hazards.", category: .airport),
        GlossaryEntry(shortForm: "GND", longForm: "Ground Control", description: "ATC frequency controlling aircraft movement on the ground except runways.", category: .airport),
        GlossaryEntry(shortForm: "TWR", longForm: "Tower", description: "ATC controlling takeoffs, landings, and traffic in the immediate airport vicinity.", category: .airport),
        GlossaryEntry(shortForm: "APP", longForm: "Approach Control", description: "ATC managing arriving and departing traffic in the terminal area.", category: .airport),
        GlossaryEntry(shortForm: "ACC", longForm: "Area Control Center", description: "ATC facility managing en-route traffic between terminal areas.", category: .airport),
        GlossaryEntry(shortForm: "DEP", longForm: "Departure Control", description: "ATC frequency for aircraft after takeoff transitioning to en-route.", category: .airport),
        GlossaryEntry(shortForm: "APRON", longForm: "Apron / Ramp", description: "Area of an aerodrome used for aircraft parking, refueling, and loading.", category: .airport),
        GlossaryEntry(shortForm: "TORA", longForm: "Takeoff Run Available", description: "Length of runway declared available for the takeoff run.", category: .airport),
        GlossaryEntry(shortForm: "TODA", longForm: "Takeoff Distance Available", description: "TORA plus any clearway available beyond the runway end.", category: .airport),
        GlossaryEntry(shortForm: "ASDA", longForm: "Accelerate-Stop Distance Available", description: "TORA plus any stopway available beyond the runway end.", category: .airport),
        GlossaryEntry(shortForm: "LDA", longForm: "Landing Distance Available", description: "Length of runway declared available for the landing roll.", category: .airport),
        GlossaryEntry(shortForm: "AGL", longForm: "Above Ground Level", description: "Height measured above the ground directly below the aircraft.", category: .airport),
        GlossaryEntry(shortForm: "AMSL", longForm: "Above Mean Sea Level", description: "Altitude measured from average sea level, used for standard altitude references.", category: .airport),
        GlossaryEntry(shortForm: "THR", longForm: "Threshold", description: "Beginning of the portion of a runway available for landing.", category: .airport),
        GlossaryEntry(shortForm: "DTHR", longForm: "Displaced Threshold", description: "Threshold not at the beginning of the runway; area before may be used for takeoff.", category: .airport),
        GlossaryEntry(shortForm: "PAPI", longForm: "Precision Approach Path Indicator", description: "Visual approach slope indicator using lights to show correct glide path.", category: .airport),
        GlossaryEntry(shortForm: "VASI", longForm: "Visual Approach Slope Indicator", description: "Array of lights showing if aircraft is above, on, or below the correct approach path.", category: .airport),
        GlossaryEntry(shortForm: "ILS CAT I", longForm: "ILS Category I", description: "ILS approach to a DH of 200 ft and RVR of 550 m.", category: .airport),
        GlossaryEntry(shortForm: "ILS CAT II", longForm: "ILS Category II", description: "ILS approach to a DH of 100 ft and RVR of 300 m.", category: .airport),
        GlossaryEntry(shortForm: "ILS CAT III", longForm: "ILS Category III", description: "ILS approach to very low or zero visibility, requiring autoland capability.", category: .airport),
        GlossaryEntry(shortForm: "ARP", longForm: "Aerodrome Reference Point", description: "Designated geographical location of an aerodrome.", category: .airport),
        GlossaryEntry(shortForm: "ATC Clearance", longForm: "ATC Clearance", description: "Authorization from ATC for an aircraft to proceed under specified conditions.", category: .airport),
        GlossaryEntry(shortForm: "PDC", longForm: "Pre-Departure Clearance", description: "Digital delivery of ATC clearance before engine start.", category: .airport),
        GlossaryEntry(shortForm: "EOBT", longForm: "Estimated Off-Block Time", description: "Estimated time an aircraft will leave the parking stand.", category: .airport),
        GlossaryEntry(shortForm: "TOBT", longForm: "Target Off-Block Time", description: "Target time for aircraft to push back, issued by Airport CDM.", category: .airport),

        GlossaryEntry(shortForm: "PAN-PAN", longForm: "Urgency Call", description: "Radio call indicating an urgent situation requiring assistance but not immediate danger.", category: .safety),
        GlossaryEntry(shortForm: "MAYDAY", longForm: "Distress Call", description: "International radio call indicating immediate danger to aircraft or persons aboard.", category: .safety),
        GlossaryEntry(shortForm: "RA", longForm: "Resolution Advisory", description: "TCAS instruction to climb or descend to avoid a traffic conflict.", category: .safety),
        GlossaryEntry(shortForm: "TA", longForm: "Traffic Advisory", description: "TCAS alert warning of nearby traffic that may become a conflict.", category: .safety),
        GlossaryEntry(shortForm: "CRM", longForm: "Crew Resource Management", description: "Training focused on effective use of all available resources for flight safety.", category: .safety),
        GlossaryEntry(shortForm: "SOP", longForm: "Standard Operating Procedure", description: "Established standardized steps for routine operations.", category: .safety),
        GlossaryEntry(shortForm: "CFIT", longForm: "Controlled Flight Into Terrain", description: "Accident where an airworthy aircraft is flown into terrain without crew awareness.", category: .safety),
        GlossaryEntry(shortForm: "LOFT", longForm: "Line-Oriented Flight Training", description: "Full-mission simulation training in realistic line scenarios.", category: .safety),
        GlossaryEntry(shortForm: "TEM", longForm: "Threat and Error Management", description: "Framework for managing threats and errors to maintain safety margins.", category: .safety),
        GlossaryEntry(shortForm: "SMS", longForm: "Safety Management System", description: "Systematic approach to managing safety risks in aviation.", category: .safety),
        GlossaryEntry(shortForm: "ICAO", longForm: "International Civil Aviation Organization", description: "UN agency setting international standards for civil aviation.", category: .safety),
        GlossaryEntry(shortForm: "IATA", longForm: "International Air Transport Association", description: "Trade association of the world's airlines promoting safe and economical air transport.", category: .safety),
        GlossaryEntry(shortForm: "EASA", longForm: "European Union Aviation Safety Agency", description: "EU agency responsible for civil aviation safety regulations.", category: .safety),
        GlossaryEntry(shortForm: "FAA", longForm: "Federal Aviation Administration", description: "US government agency regulating civil aviation.", category: .safety),
        GlossaryEntry(shortForm: "AAIB", longForm: "Air Accident Investigation Branch", description: "UK body investigating civil aircraft accidents and incidents.", category: .safety),
        GlossaryEntry(shortForm: "ASR", longForm: "Air Safety Report", description: "Report filed when a safety-related event or hazard is observed.", category: .safety),
        GlossaryEntry(shortForm: "MOR", longForm: "Mandatory Occurrence Report", description: "Report that must be filed for specific safety occurrences by regulation.", category: .safety),
        GlossaryEntry(shortForm: "AIRPROX", longForm: "Aircraft Proximity Event", description: "Situation where the distance between aircraft is considered a risk.", category: .safety),
        GlossaryEntry(shortForm: "TCAS RA", longForm: "TCAS Resolution Advisory", description: "Instruction from TCAS system requiring immediate climb or descent.", category: .safety),
        GlossaryEntry(shortForm: "ELT", longForm: "Emergency Locator Transmitter", description: "Device that transmits a distress signal to help locate aircraft in emergencies.", category: .safety),
        GlossaryEntry(shortForm: "SSA", longForm: "System Safety Assessment", description: "Process evaluating the safety of aircraft systems against certification requirements.", category: .safety)
    ]
}
