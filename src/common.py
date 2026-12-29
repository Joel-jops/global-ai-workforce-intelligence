from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
RAW, PROC = ROOT/"data/raw", ROOT/"data/processed"
IMAGES, MODELS, PBI = ROOT/"images", ROOT/"models", ROOT/"powerbi/processed_powerbi_data"
CAPS = {"Lang":"Language","Soc":"Social interaction","ProbSolv":"Problem solving","Creativity":"Creativity",
        "Metacognition":"Metacognition and critical thinking","KLM":"Knowledge, learning and memory",
        "Vision":"Vision","Manip":"Manipulation","Robot":"Robotic intelligence"}
GAPS = [f"gap_{k.lower()}" for k in CAPS]
SOC = {"11":"Management","13":"Business and Financial Operations","15":"Computer and Mathematical",
 "17":"Architecture and Engineering","19":"Life, Physical and Social Science","21":"Community and Social Service",
 "23":"Legal","25":"Educational Instruction and Library","27":"Arts, Design, Entertainment, Sports and Media",
 "29":"Healthcare Practitioners and Technical","31":"Healthcare Support","33":"Protective Service",
 "35":"Food Preparation and Serving","37":"Building and Grounds Cleaning and Maintenance",
 "39":"Personal Care and Service","41":"Sales","43":"Office and Administrative Support",
 "45":"Farming, Fishing and Forestry","47":"Construction and Extraction",
 "49":"Installation, Maintenance and Repair","51":"Production","53":"Transportation and Material Moving",
 "55":"Military Specific"}
