const CARDS_INFO = { 
	"asset_1" : ["wood", "มูลค่า 1/2 ใช้สร้างสิ่งมหัศจรรย์เมื่อรวมครบ 1", "วัสดุก่อสร้างพื้นฐาน"],
	"asset_2" : ["brick", "มูลค่า 1/4 ใช้สร้างสิ่งมหัศจรรย์เมื่อรวมครบ 1", "ทรัพยากรก่อสร้างที่หาง่าย"],
	"asset_4" : ["vase", "มูลค่า 3/4 ใช้สร้างสิ่งมหัศจรรย์เมื่อรวมครบ 1", "ทรัพยากรวัฒนธรรม"],
	"asset_3" : ["rock", "มูลค่า 1/8 สามารถนับเป็น 1 ครั้งเมื่อสร้างสิ่งมหัศจรรย์", "หินที่แข็งแรงและทนทาน"],

	"science_1" : ["compass", "มูลค่า 1/2 หากรวมครบ 1 รับโทเคนสีเขียว 1 อัน", "อุปกรณ์สำหรับนำทาง"],
	"science_2" : ["scale", "มูลค่า 1/4 หากรวมครบ 1 รับโทเคนสีเขียว 1 อัน", "เครื่องมือวัดน้ำหนัก"],
	"science_4" : ["puppet", "มูลค่า 3/4 หากรวมครบ 1 รับโทเคนสีเขียว 1 อัน", "สัญลักษณ์แห่งการเรียนรู้และวัฒนธรรม"],
	"science_3" : ["book", "มูลค่า 1/8 สามารถนับเป็น 2 ครั้งเพื่อรับโทเคนสีเขียว", "แหล่งความรู้"],

	"militaly_1" : ["immortal warrior", "เป็นการ์ดแดงถาวร ให้พลังรบ 1 ทุกศึก", "นักรบผู้เป็นตำนานนิรันดร์"],
	"militaly_2" : ["protector", "ให้พลังรบ 1 และเปิดเหรียญสงคราม 1 อัน", "ผู้คุ้มกันในสนามรบ"],
	"militaly_3" : ["warriors join forces", "ให้พลังรบ 1 และเปิดเหรียญสงคราม 2 อัน", "กองกำลังที่รวมตัวเป็นหนึ่ง"],

	"score_1" : ["cat", "มีค่า 3 VP เมื่อได้มา รับโทเคนแมว ผู้ถือแมวสามารถดูไพ่กองกลางได้", "สัญลักษณ์แห่งความลึกลับ"],
	"score_2" : ["crown", "มีค่า 5 VP ไม่มีผลอื่น", "ตราแห่งราชวงศ์"],

	"asset_gold" : ["gold coin", "แทนค่าการ์ดสีน้ำตาลหนึ่งใบ (1/2, 1/4, 3/4 หรือ 1/8) ใช้สร้างสิ่งมหัศจรรย์", "สกุลเงินล้ำค่าสำหรับการค้า"],
	"science_gold" : ["gold bars", "แทนค่าการ์ดสีเขียวหนึ่งใบ (1/2, 1/4, 3/4 หรือ 1/8) ใช้รับโทเคนสีเขียว", "สัญลักษณ์แห่งความมั่งคั่งทางวิทยาการ"],
}

const LEADER_INFO = { 
	"King_Ashoka" : [
		"Emperor Ashoka the Great",
		"ไม่มี",
		"กษัตริย์แห่งจักรวรรดิโมริยะ (268–232 BCE) ผู้ขยายอาณาจักร และเผยแผ่พุทธศาสนาหลังสงครามกลิงคะ"
	],
	"Qin_Shi_Huang" : [
		"Qin Shi Huang",
		"ไม่มี",
		"จักรพรรดิองค์แรกของจีน (221–210 BCE) ผู้รวมแผ่นดินจีน วางมาตรฐานกฎหมาย และสร้างกำแพงเมืองจีนยุคแรก"
	],
	"Emperor_Caesar" : [
		"Julius Caesar",
		"ไม่มี",
		"แม่ทัพและผู้นำโรมัน (100–44 BCE) ผู้ขยายอำนาจโรมและปูทางสู่ยุคจักรวรรดิ"
	],
	"King_Ramesses" : [
		"Pharaoh Ramesses",
		"ไม่มี",
		"ฟาโรห์แห่งอียิปต์ (1279–1213 BCE) มีชื่อเสียงด้านการศึกและงานสถาปัตยกรรม เช่น อาบูซิมเบล"
	]
}

const TOKEN_INFO = { 
	"3": [
		"3",
		"ได้รับ 3 คะแนน",
		"แทนการเติบโตของเมืองและโครงสร้างพื้นฐาน"
	],
	"5": [
		"5",
		"ได้รับ 5 คะแนน",
		"แทนการเติบโตของเมืองและโครงสร้างพื้นฐาน"
	],
	"10": [
		"10",
		"ได้รับ 10 คะแนน",
		"แทนการเติบโตของเมืองและโครงสร้างพื้นฐาน"
	],
	"urbanism": [
		"Urbanism",
		"เมื่อคุณจั่วการ์ดสีน้ำเงินหรือสีน้ำตาล ให้จั่วเพิ่มอีก 1 ใบ",
		"แทนการเติบโตของเมืองและโครงสร้างพื้นฐาน"
	],
	"science": [
		"Science",
		"เมื่อคุณจั่วการ์ดสีเขียวหรือสีแดง ให้จั่วเพิ่มอีก 1 ใบ",
		"สื่อถึงความรู้ การค้นพบ และความก้าวหน้าทางเทคโนโลยี"
	],
	"economy": [
		"Economy",
		"เมื่อคุณจั่วการ์ดทอง 1 ใบ แปลงเป็นทอง 2 ใบ",
		"สะท้อนความมั่งคั่ง การค้า และการบริหารทรัพยากร"
	],
	"insight": [
		"Insight",
		"เมื่อคุณจั่วการ์ดทอง 1 ใบ ให้จั่วเพิ่ม 1 ใบ",
		"แทนปัญญาและการได้โอกาสมากขึ้นจากทุกสถานการณ์"
	],
	"tactics": [
		"Tactics",
		"เพิ่ม +2 โล่ให้พลังรบ",
		"แทนยุทธวิธีและการจัดทัพในสนามรบ"
	],
	"engineering": [
		"Engineering",
		"เมื่อคุณสร้างสิ่งมหัศจรรย์ 1 ขั้น ให้จั่วการ์ด 2 ใบ",
		"สัญลักษณ์ของทักษะสถาปัตยกรรมและนวัตกรรมการก่อสร้าง"
	],
	"resourceful": [
		"Resourceful",
		"เมื่อคุณได้โทเคน 1 อัน ให้จั่วการ์ด 2 ใบ",
		"แทนความสามารถในการใช้ทรัพยากรอย่างมีประสิทธิภาพ"
	],
	"warfare_efficiency": [
		"Warfare Efficiency",
		"+1 คะแนนต่อเหรียญชัยชนะ",
		"สะท้อนกองทัพที่มีวินัยและการจัดการที่ยอดเยี่ยม"
	],
	"faith": [
		"Faith",
		"เมื่อจบเกม ได้ +1 คะแนนต่อการ์ดสีน้ำเงิน",
		"แทนบทบาทของศาสนาและอิทธิพลทางจิตวิญญาณ"
	],
	"grand_design": [
		"Grand Design",
		"เมื่อจบเกม หากมี 1 โทเคน ได้ 4 คะแนน หากมี 2 โทเคน ได้ 12 คะแนน",
		"แทนวิสัยทัศน์ใหญ่และการบรรลุผลงานระดับมหึมา"
	],
	"scholarly_pursuit": [
		"Scholarly Pursuit",
		"+2 คะแนนต่อโทเคนสีเขียว",
		"สะท้อนการแสวงหาความรู้ ปรัชญา และวิทยาการ"
	],
	"peaceful": [
		"Peaceful",
		"จั่ว 2 ใบ และปิดเหรียญสงคราม",
		"แทนการทูต ความสงบ และการหลีกเลี่ยงความขัดแย้ง"
	],
	"sneak_attack": [
		"Sneak Attack",
		"+1 โล่ และบังคับเกิดสงคราม",
		"สัญลักษณ์ของการโจมตีแบบฉับพลัน"
	],
	"legacy": [
		"Legacy",
		"เมื่อจบเกม หากคุณสร้างสิ่งมหัศจรรย์ครบทุกขั้น ได้ 12 คะแนน มิฉะนั้นได้ 4 คะแนน",
		"แทนมรดกและผลงานที่ยั่งยืน"
	]
}

const WONDER_INFO = {
	"Ashoka_Pillar": [
		"Ashoka Pillars",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"เสาหินอโศกเป็นเสาศิลาโบราณที่สร้างโดยจักรพรรดิอโศก (268–232 BCE) เพื่อเผยแผ่พระธรรมและราชโองการ โดยมีสัญลักษณ์สำคัญคือหัวสิงห์แห่งสารนาถ"
	],
	"Sanchi_Stupa": [
		"Sanchi Stupa",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"สาญจีสถูปสร้างโดยจักรพรรดิอโศกในคริสต์ศตวรรษที่ 3 BCE เป็นหนึ่งในโบราณสถานพุทธที่เก่าแก่ที่สุด มีซุ้มประตูแกะสลักงดงามในยุคต่อมา"
	],
	"Nalanda": [
		"Nalanda University",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"นาลันทาเป็นศูนย์กลางการเรียนรู้พุทธศาสนาชื่อดัง ก่อตั้งในคริสต์ศตวรรษที่ 5 และดึงดูดนักปราชญ์จากทั่วโลกจนถึงการถูกทำลายในศตวรรษที่ 12"
	],
	"Ajanta_Caves": [
		"Ajanta Caves",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ถ้ำอชันตา (2 BCE–10 CE) มีภาพเขียนและสถาปัตยกรรมอันวิจิตร เป็นศาสนสถานพุทธ–ฮินดูที่โด่งดังในรัฐมหาราษฏระ"
	],
	"Silk_Road": [
		"Indian Silk Road",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"เส้นทางสายไหมเชื่อมอินเดียกับเอเชียกลาง จีน และทะเลเมดิเตอร์เรเนียน เป็นเส้นทางการค้าและแลกเปลี่ยนวัฒนธรรมสำคัญ"
	],
	"Mahabodhi": [
		"Mahabodhi Temple",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"วัดมหาโพธิ์เป็นสถานที่พระพุทธเจ้าตรัสรู้ ใต้ต้นพระศรีมหาโพธิ์ที่พุทธคยา เป็นมรดกโลกทางวัฒนธรรมที่สำคัญ"
	],
	"Pataliputra": [
		"Ancient City of Pataliputra",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ปาตลีบุตรเป็นเมืองหลวงของจักรวรรดิโมริยะและคุปตะ เป็นศูนย์กลางการค้าและการปกครองสำคัญที่สุดแห่งหนึ่งในประวัติศาสตร์อินเดีย"
	],

	"Great_Wall": [
		"Great Wall of China",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"กำแพงเมืองจีนเป็นป้องกันการรุกรานและเป็นสัญลักษณ์แห่งความแข็งแกร่งของจีน สร้างต่อเนื่องหลายยุคสมัย"
	],
	"Mausoleum": [
		"Mausoleum of Qin Shi Huang",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"สุสานจักรพรรดิจิ๋นซีมีนักรบดินเผานับพัน เป็นหนึ่งในการค้นพบทางโบราณคดีที่ยิ่งใหญ่ที่สุด"
	],
	"Emperor_Road": [
		"Imperial Road System",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"เส้นทางหลวงเชื่อมเมืองต่าง ๆ ช่วยให้การค้าและการเดินทัพสะดวกขึ้นมาก"
	],
	"Lingchu_Canal": [
		"Lingqu Canal",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"คลองหลิงฉู่มีอายุมากกว่า 2,000 ปี เชื่อมแม่น้ำสำคัญและสนับสนุนการค้าและชลประทานของจีน"
	],
	"Ahfang_Palace": [
		"Epang Palace",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"วังเอี้ยนฝางเป็นโครงการสถาปัตยกรรมยักษ์ใหญ่ของราชวงศ์ฉิน แม้จะไม่เสร็จสมบูรณ์แต่เป็นสัญลักษณ์แห่งอำนาจ"
	],
	"Shifang_Tower": [
		"Shifan Tower",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"หอชือฟางเป็นสถาปัตยกรรมจีนเก่าแก่ที่โดดเด่นทั้งด้านวัฒนธรรมและงานช่าง"
	],
	"Changan_Arch": [
		"Triumphal Arch of Chang’an",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ซุ้มประตูฉางอันสร้างเพื่อเฉลิมฉลองการรวมแผ่นดินและชัยชนะของจักรวรรดิ"
	],

	"Colosseum": [
		"Colosseum",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"โคลอสเซียมเป็นสนามประลองอันยิ่งใหญ่ของโรมสำหรับการแสดงและศึกกลาดิเอเตอร์"
	],
	"Roman_Road": [
		"Roman Road Network",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ถนนโรมันเชื่อมเมืองต่าง ๆ เป็นเครือข่ายที่ช่วยขยายอำนาจของโรม"
	],
	"Aqueduct": [
		"Aqueduct",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ท่อน้ำโรมันเป็นสิ่งก่อสร้างวิศวกรรมระดับโลกที่ลำเลียงน้ำเข้าสู่เมือง"
	],
	"Legion_Camp": [
		"Legionary Barracks",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ค่ายทหารเป็นศูนย์กลางการฝึกและวางกำลังพลที่สร้างกองทัพโรมให้แข็งแกร่ง"
	],
	"Hadrians_Wall": [
		"Hadrian's Wall",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"กำแพงนี้สร้างขึ้นเพื่อป้องกันการรุกรานและเป็นเขตแดนตอนเหนือของจักรวรรดิโรมัน"
	],
	"Roman_Forum": [
		"Roman Forum",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ฟอรั่มเป็นศูนย์กลางการเมือง ศาสนา และการค้าของโรม"
	],
	"Constantine_Arch": [
		"Arch of Constantine",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"สร้างเพื่อเฉลิมฉลองชัยชนะของจักรพรรดิคอนสแตนติน"
	],

	"Obelisk": [
		"Obelisk of Knowledge",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"โอเบลิสก์เป็นสัญลักษณ์แห่งปัญญาและความรู้ในอารยธรรมโบราณ"
	],
	"Secret_Tomb": [
		"Tomb of Secrets",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"เป็นสุสานโบราณที่เก็บสมบัติและความลับของอารยธรรม"
	],
	"Karnak_Temple": [
		"Temple of Karnak",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"วิหารคาร์นักเป็นศูนย์กลางศาสนาที่สำคัญของอียิปต์ที่สร้างต่อเนื่องหลายพันปี"
	],
	"Nile_Irrigation": [
		"Nile Irrigation System",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ระบบชลประทานช่วยให้เกษตรกรรมของอียิปต์รุ่งเรืองมาก"
	],
	"Thebes_Market": [
		"Market of Thebes",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ตลาดธีบส์เป็นศูนย์กลางการค้าสำคัญในอียิปต์โบราณ"
	],
	"Pyramids": [
		"Pyramids",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"พีระมิดกิซาสร้างเป็นสุสานของฟาโรห์ แสดงถึงวิศวกรรมชั้นสูง"
	],
	"Lighthouse": [
		"Lighthouse of Pharos (Alexandria)",
		"มีค่าเท่ากับ 5 คะแนน ตามจำนวนผลบวกของการ์ดสีน้ำตาล ตั่งแต่ 1-3 สูงสุดได้รับ 15 คะแนน",
		"ประภาคารฟาโรสเป็นหนึ่งในเจ็ดสิ่งมหัศจรรย์โลก ทำหน้าที่นำทางเรือที่เข้าอเล็กซานเดรีย"
	]
}

const war = {
	"war" : [
		"Victory Token",
		"มีค่า 5 คะแนน",
		"ได้รับเมื่อชนะการต่อสู้"
	],
}


#const CARDS_INFO = {#name , ability, description
	#"asset_1" : ["wood", "Value 1/2. Used to complete a Wonder when total = 1.", "Basic building material."],
	#"asset_2" : ["brick", "Value 1/4. Used to complete a Wonder when total = 1.", "Common construction resource."],
	#"asset_4" : ["vase", "Value 3/4. Used to complete a Wonder when total = 1.", "Cultural artifact resource."],
	#"asset_3" : ["rock", "Value 1/8. Can be counted twice when completing a Wonder.", "Heavy durable stone."],
#
	#"science_1" : ["compass", "Value 1/2. Take a Green Token when total = 1.", "Navigation tool."],
	#"science_2" : ["scale", "Value 1/4. Take a Green Token when total = 1.", "Measurement balance."],
	#"science_4" : ["puppet", "Value 3/4. Take a Green Token when total = 1.", "Symbol of culture and learning."],
	#"science_3" : ["book", "Value 1/8 ×2. Can be counted twice when total = 1 to gain a Green Token.", "Source of knowledge."],
#
	#"militaly_1" : ["immortal warrior", "Permanent Red Card. Counts as 1 Battle Strength every War.", "Legendary eternal soldier."],
	#"militaly_2" : ["protector", "Counts as 1 Battle Strength and reveals 1 War Token when played.", "Guardian in battle."],
	#"militaly_3" : ["warriors join forces", "Counts as 1 Battle Strength and reveals 2 War Tokens when played.", "United battle force."],
#
	#"score_1" : ["cat", "Worth 2 VP. When drawn, gain Cat Token; Cat Token holder may peek at center deck.", "Symbol of mystery and power."],
	#"score_2" : ["crown", "Worth 3 VP. No other effect.", "Royal insignia of rule."],
#
	#"asset_gold" : ["gold coin", "Replaces any one Brown Card value (1/2, 1/4, 3/4, or 1/8). Used for Wonders.", "Precious trade currency."],
	#"science_gold" : ["gold bars", "Replaces any one Green Card value (1/2, 1/4, 3/4, or 1/8). Used for Green Token.", "Symbol of wealth in science."],
#}
#
#const LEADER_INFO = { #name , ability, description
	#"King_Ashoka" : ["Emperor Ashoka the Great","When you draw 2 blue cards, draw 1 card.","Indian Maurya ruler (268–232 BCE) who expanded the empire and promoted Buddhism after the Kalinga War."],
	#"Qin_Shi_Huang" : ["Qin Shi Huang","When you create 1 Wonder, draw 1 card.","First Emperor of China (221–210 BCE), unified China, standardized laws, and built the first Great Wall."],
	#"Emperor_Caesar" : ["Julius Caesar","attack with a power that is 2 Combat Values ​​higher than your opponent, you will receive 1 Victory Coin.","Roman general and statesman (100–44 BCE), expanded Rome through conquest and paved the way for the empire."],
	#"King_Ramesses" : ["Pharaoh Ramesses","When you get 1 green token, draw 1 card.","Egyptian ruler (1279–1213 BCE), famed for military campaigns and monumental temples like Abu Simbel."]
#}
#
#const TOKEN_INFO = { #name , ability, description
	#"urbanism": [
		#"Urbanism",
		#"When you draw a Blue or Brown card, draw 1 additional card.",
		#"Represents the growth of cities and infrastructure supporting population and trade."
	#],
	#"science": [
		#"Science",
		#"When you draw a Green or Red card, draw 1 additional card.",
		#"Symbolizes knowledge, discovery, and technological advancement."
	#],
	#"economy": [
		#"Economy",
		#"When you draw 1 Gold card, convert it into 2.",
		#"Reflects wealth, trade, and resource management that strengthen civilizations."
	#],
	#"insight": [
		#"Insight",
		#"When you draw 1 Gold card, draw 1 additional card.",
		#"Represents wisdom and the ability to gain more from every opportunity."
	#],
	#"tactics": [
		#"Tactics",
		#"Add +2 shields to your military strength.",
		#"Represents strategic warfare and battlefield maneuvers."
	#],
	#"engineering": [
		#"Engineering",
		#"When you build 1 stage of a Wonder, draw 2 cards.",
		#"Symbolizes architectural skill and construction innovation."
	#],
	#"resourceful": [
		#"Resourceful",
		#"When you gain a token, draw 2 cards.",
		#"Represents adaptability and efficient use of resources."
	#],
	#"warfare_efficiency": [
		#"Warfare Efficiency",
		#"+1 point per Victory Token.",
		#"Reflects disciplined armies and effective military organization."
	#],
	#"faith": [
		#"Faith",
		#"At the end of the game, +1 point per Blue card.",
		#"Symbolizes religion and spiritual influence in society."
	#],
	#"grand_design": [
		#"Grand Design",
		#"At the end of the game, if you have 1 token, gain 4 points. If you have 2 tokens, gain 12 points.",
		#"Represents visionary planning and monumental achievements when fully realized."
	#],
	#"scholarly_pursuit": [
		#"Scholarly Pursuit",
		#"+2 points per Green token you have.",
		#"Reflects the pursuit of wisdom, philosophy, and scientific progress."
	#],
	#"peaceful": [
		#"Peaceful",
		#"Draw 2 cards and close the war token.",
		#"Represents diplomacy, harmony, and avoidance of conflict."
	#],
	#"sneak_attack": [
		#"Sneak Attack",
		#"+1 shield and force a war.",
		#"Symbolizes sudden strikes and surprise military offensives."
	#],
	#"legacy": [
		#"Legacy",
		#"At the end of the game, if you have completed all stages of a Wonder, gain 12 points, otherwise 4 points.",
		#"Represents lasting heritage and monumental achievements."
	#]
#}
#
#const WONDER_INFO = {
	#"Ashoka_Pillar": ["Ashoka Pillars", "Draw 2 cards from the center deck.", "The Ashoka Pillars are ancient stone columns built by Emperor Ashoka (268–232 BCE) to spread Buddhist teachings and his edicts. They feature inscriptions and symbolic capitals, with the Lion Capital at Sarnath being the most famous."],
	#"Sanchi_Stupa": ["Sanchi Stupa", "Discard 1 card from your hand to draw 3 cards from your left and right decks.", "The Sanchi Stupa, built in the 3rd century BCE by Emperor Ashoka in Madhya Pradesh, India, is one of the oldest stone structures in India. It is a Buddhist monument that enshrines relics of the Buddha and symbolizes his teachings, with elaborately carved gateways added later during the 1st century BCE."],
	#"Nalanda": ["Nalanda University", "Change a War Token’s state to Peace and then draw 1 card.", "Nalanda University Founded in the 5th century CE in Bihar, India, Nalanda was a renowned Buddhist learning center attracting scholars worldwide until its destruction in the 12th century."],
	#"Ajanta_Caves": ["Ajanta Caves", "Gain +1 point per Blue card.", "The Ajanta Caves (2nd century BCE–10th century CE) in Maharashtra, India, are remarkable rock-cut monuments featuring Buddhist monasteries and temples, as well as Hindu and Jain shrines, renowned for their paintings, sculptures, and architectural grandeur."],
	#"Silk_Road": ["Indian Silk Road", "Gain +1.5 points for each Wonder you build.", "The Indian Silk Road was a vital trade network connecting India with Central Asia, China, and the Mediterranean. It carried silk, spices, gems, and also spread Buddhism and cultural exchange."],
	#"Mahabodhi": ["Mahabodhi Temple", "Gain +2 points per Blue card.", "The Mahabodhi Temple in Bodh Gaya, India, marks the site where Siddhartha Gautama attained enlightenment under the Bodhi Tree. It is one of the oldest Buddhist temples and a UNESCO World Heritage Site."],
	#"Pataliputra": ["Ancient City of Pataliputra", "Gain +7 points.", "Pataliputra, the capital of several great Indian empires such as the Maurya and Gupta, was a major political, cultural, and trade center of ancient India. It stood as one of the largest and most prosperous cities of its time."],
#
	#"Great_Wall": ["Great Wall of China", "Gain +1 combat power.", "The Great Wall of China, built and expanded over centuries, protected Chinese states and empires from invasions. It is the world’s longest fortification and a symbol of resilience and unity."],
	#"Mausoleum": ["Mausoleum of Qin Shi Huang", "Discard 1 card from your hand to draw 3 cards from your left and right decks.", "Built for China’s first emperor, Qin Shi Huang, the mausoleum is guarded by thousands of life-sized terracotta warriors. It reflects the emperor’s power and one of the greatest archaeological discoveries in history."],
	#"Emperor_Road": ["Imperial Road System", "Draw 2 cards from the left and right decks.", "The Imperial Road System, built by ancient empires like Persia, connected distant regions for trade, communication, and military movement, facilitating economic and cultural exchange across vast territories."],
	#"Lingchu_Canal": ["Lingqu Canal", "Gain +1.5 points for each Wonder you build.", "The Lingqu Canal in China, built over 2,000 years ago, connects the Xiang and Li Rivers. It enabled transportation, irrigation, and trade, becoming one of the world’s oldest and most important canals."],
	#"Ahfang_Palace": ["Epang Palace", "When you win a battle with combat power at least 2 higher than your opponent, gain 1 extra victory coin.", "Epang Palace, built during the Qin Dynasty in China, was a massive imperial palace symbolizing the emperor’s power and ambition, though it was never fully completed."],
	#"Shifang_Tower": ["Shifan Tower", "Gain +7 points.", "Shifan Tower was an ancient Chinese structure renowned for its architectural innovation and cultural significance, serving as a symbol of local power and artistry."],
	#"Changan_Arch": ["Triumphal Arch of Chang’an", "At the end of the game, if you have the highest victory coin, gain 8 bonus points.", "The Triumphal Arch of Chang’an celebrated the unification of China and imperial victories, symbolizing national strength and cultural achievement."],
#
	#"Colosseum": ["Colosseum", "Gain +1 combat power.", "The Colosseum in Rome was a grand amphitheater used for gladiatorial games and public spectacles, showcasing Roman engineering and social culture."],
	#"Roman_Road": ["Roman Road Network", "Draw 2 cards from the central deck.", "The Roman Road Network connected cities across the Roman Empire, facilitating trade, military movements, and communication, contributing to Rome’s dominance."],
	#"Aqueduct": ["Aqueduct", "Gain +5 points.", "Roman aqueducts were engineering marvels that transported water from distant sources into cities and towns, supporting public health, agriculture, and urban growth."],
	#"Legion_Camp": ["Legionary Barracks", "Gain 6 bonus points if you have the highest number of victory coin.", "The Legionary Barracks housed Roman soldiers, serving as training, living, and strategic centers that maintained Rome’s military strength and discipline."],
	#"Hadrians_Wall": ["Hadrian's Wall", "Forces engagement in war.", "Hadrian’s Wall in northern Britain was built by the Romans to defend against invasions and mark the northern boundary of the empire."],
	#"Roman_Forum": ["Roman Forum", "Gain 3 points for each green token you have.", "The Roman Forum was the center of political, religious, and commercial life in ancient Rome, hosting important ceremonies, markets, and government activities."],
	#"Constantine_Arch": ["Arch of Constantine", "At the end of the game, gain 1 point for each victory token you coin.", "The Arch of Constantine in Rome commemorates Emperor Constantine’s victory at the Battle of Milvian Bridge and celebrates imperial power and triumph."],
#
	#"Obelisk": ["Obelisk of Knowledge", "Draw 2 cards from the central deck.", "The Obelisk of Knowledge symbolizes wisdom and learning, often erected in ancient civilizations to honor knowledge, culture, and religious beliefs."],
	#"Secret_Tomb": ["Tomb of Secrets", "Discard 1 card from your hand to draw 3 cards from either the left or right deck.", "The Tomb of Secrets is an ancient burial site shrouded in mystery, containing hidden treasures and inscriptions that reveal cultural and historical insights."],
	#"Karnak_Temple": ["Temple of Karnak", "Choose 1 green token.", "The Temple of Karnak in Egypt is a vast religious complex dedicated to the god Amun, showcasing monumental architecture and centuries of religious devotion."],
	#"Nile_Irrigation": ["Nile Irrigation System", "Gain +1 point for each Blue card you own.", "The Nile Irrigation System enabled ancient Egyptians to control flooding and distribute water efficiently, supporting agriculture and sustaining civilization."],
	#"Thebes_Market": ["Market of Thebes", "Gain +5 points.", "The Market of Thebes was a bustling center of trade and commerce in ancient Egypt, connecting local goods with long-distance trade networks."],
	#"Pyramids": ["Pyramids", "Gain +3 points for each green token you have.", "The Pyramid of Giza, built as a tomb for Pharaoh Khufu, is one of the Seven Wonders of the Ancient World and showcases extraordinary engineering and architectural skill."],
	#"Lighthouse": ["Lighthouse of Pharos (Alexandria)", "Gain +2 points for each Blue card you own.", "The Lighthouse of Pharos, one of the Seven Wonders of the Ancient World, guided sailors safely into Alexandria’s harbor with its towering structure and beacon."]
#}
#const war = {#name , ability, description
	#"war" : ["Victory Token", "It is worth 3 victory points at the end of the game.", "Obtained when winning a battle"],
#}
