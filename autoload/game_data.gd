extends Node
## Kho dữ liệu trung tâm của Inside Me – Khám phá cơ thể:
## 5 khu vực, 20 cơ quan, 40 câu hỏi trắc nghiệm, manh mối thám tử, quá trình sinh học, cấp độ và thành tựu.

const SCORE_PUZZLE_ORGAN := 10
const SCORE_DETECTIVE_ORGAN := 10
const SCORE_PROCESS_COMPLETE := 20
const SCORE_QUIZ_CORRECT := 10
const SCORE_ZONE_COMPLETE := 50
const SCORE_GAME_COMPLETE := 200

const ZONE_ORDER := [
	"brain_zone",
	"oxygen_world",
	"food_factory",
	"filter_station",
	"movement_world",
]

const ZONES := {
	"brain_zone": {
		"id": "brain_zone",
		"title": "Brain Zone",
		"vi_title": "Vùng não bộ",
		"system_name": "Hệ thần kinh",
		"color": Color("#D5BAFF"),
		"accent": Color("#8B5CF6"),
		"bg_tint": Color("#F5EEFF"),
		"icon_organ": "brain",
		"description": "Khám phá trung tâm điều khiển của cơ thể! Não bộ và tủy sống phối hợp tiếp nhận thông tin, suy nghĩ và tạo ra phản xạ nhanh nhạy.",
		"goal": "Tìm hiểu vị trí và chức năng của não bộ, tủy sống và cách hệ thần kinh xử lý phản xạ.",
		"organs": ["brain", "spinal_cord"],
		"process_title": "Hành trình tín hiệu phản xạ",
		"process_desc": "Sắp xếp các bước khi bạn chạm tay vào vật nóng và rụt tay lại:",
	},
	"oxygen_world": {
		"id": "oxygen_world",
		"title": "Oxygen World",
		"vi_title": "Thế giới oxy",
		"system_name": "Hệ hô hấp & Tuần hoàn",
		"color": Color("#FFB3C6"),
		"accent": Color("#EC4899"),
		"bg_tint": Color("#FFF0F4"),
		"icon_organ": "heart",
		"description": "Cùng theo chân từng hạt oxy đi từ phổi vào tim rồi lan tỏa qua mạng lưới mạch máu nuôi sống mọi tế bào trong cơ thể!",
		"goal": "Hiểu mối liên hệ mật thiết giữa phổi (trao đổi khí), tim (bơm máu) và mạch máu (vận chuyển).",
		"organs": ["heart", "lungs", "blood_vessels"],
		"process_title": "Đường đi của oxy và máu",
		"process_desc": "Sắp xếp và nối các bước vận chuyển oxy đi khắp cơ thể:",
	},
	"food_factory": {
		"id": "food_factory",
		"title": "Food Factory",
		"vi_title": "Nhà máy tiêu hóa",
		"system_name": "Hệ tiêu hóa",
		"color": Color("#FFD6A5"),
		"accent": Color("#F97316"),
		"bg_tint": Color("#FFF7EC"),
		"icon_organ": "stomach",
		"description": "Chào mừng đến nhà máy năng lượng! Thức ăn đi qua một dây chuyền tuyệt vời gồm 7 cơ quan để biến thành dưỡng chất nuôi cơ thể.",
		"goal": "Nắm rõ trình tự đi qua của thức ăn và vai trò hỗ trợ của gan, tụy, ruột non, ruột già.",
		"organs": ["mouth", "esophagus", "stomach", "liver", "pancreas", "small_intestine", "large_intestine"],
		"process_title": "Hành trình tiêu hóa thức ăn",
		"process_desc": "Sắp xếp đúng thứ tự thức ăn đi qua đường tiêu hóa:",
	},
	"filter_station": {
		"id": "filter_station",
		"title": "Filter Station",
		"vi_title": "Trạm lọc",
		"system_name": "Hệ tiết niệu",
		"color": Color("#A0D2F7"),
		"accent": Color("#0EA5E9"),
		"bg_tint": Color("#EEF8FF"),
		"icon_organ": "left_kidney",
		"description": "Trạm lọc thông minh giúp làm sạch máu mỗi ngày! Khám phá cách hai quả thận tạo ra nước tiểu và lưu trữ ở bàng quang.",
		"goal": "Hiểu vai trò lọc máu của thận và đường đi của nước tiểu ra khỏi cơ thể.",
		"organs": ["left_kidney", "right_kidney", "bladder"],
		"process_title": "Đường đi của nước tiểu",
		"process_desc": "Nối và sắp xếp đúng đường đi của nước tiểu trong hệ tiết niệu:",
	},
	"movement_world": {
		"id": "movement_world",
		"title": "Movement World",
		"vi_title": "Thế giới vận động",
		"system_name": "Hệ xương & Hệ cơ",
		"color": Color("#A8E6CF"),
		"accent": Color("#10B981"),
		"bg_tint": Color("#EFFCF6"),
		"icon_organ": "skull",
		"description": "Hệ xương tạo khung vững chắc, bảo vệ các cơ quan quý giá, còn cơ bắp giúp chúng ta chạy nhảy, cười đùa và cử động linh hoạt!",
		"goal": "Nhận diện các bộ phận xương chính, cơ bắp và cách chúng phối hợp tạo chuyển động.",
		"organs": ["skull", "ribs", "spine", "pelvis", "muscles"],
		"process_title": "Cơ chế tạo chuyển động",
		"process_desc": "Sắp xếp đúng trình tự khi cơ thể thực hiện một cử động:",
	},
}

# Tọa độ chuẩn hóa (normalized) trên khung BodyModel (gốc tọa độ trung tâm, x: -1..1, y: -1..1)
const ORGANS := {
	# --- Brain Zone (2) ---
	"brain": {
		"id": "brain",
		"name": "Não bộ",
		"zone": "brain_zone",
		"location": "Bên trong hộp sọ ở phần đầu",
		"function": "Trung tâm điều khiển suy nghĩ, cảm xúc, trí nhớ, ngôn ngữ và mọi hoạt động của cơ thể.",
		"fun_fact": "Não người chiếm khoảng 2% cân nặng nhưng tiêu thụ tới 20% năng lượng của toàn bộ cơ thể!",
		"color": Color("#F4A6C1"),
		"pos": Vector2(0.0, -0.78),
		"hint": "Cơ quan điều khiển nằm cao nhất, bên trong hộp sọ.",
		"puzzle_radius": 0.14,
	},
	"spinal_cord": {
		"id": "spinal_cord",
		"name": "Tủy sống",
		"zone": "brain_zone",
		"location": "Chạy dọc bên trong cột sống từ cổ xuống thắt lưng",
		"function": "Truyền tín hiệu thần kinh giữa não bộ và cơ thể, đồng thời điều khiển các phản xạ nhanh.",
		"fun_fact": "Nhờ tủy sống, tay bạn có thể rụt lại khỏi vật nóng chỉ trong tích tắc trước cả khi não kịp cảm thấy đau!",
		"color": Color("#FDE68A"),
		"pos": Vector2(0.0, -0.22),
		"hint": "Dải dây thần kinh chạy dọc giữa lưng nối liền với não bộ.",
		"puzzle_radius": 0.13,
	},
	# --- Oxygen World (3) ---
	"heart": {
		"id": "heart",
		"name": "Tim",
		"zone": "oxygen_world",
		"location": "Ở giữa lồng ngực, hơi lệch về bên trái",
		"function": "Bơm máu giàu oxy và dưỡng chất đi nuôi khắp cơ thể qua hệ thống mạch máu.",
		"fun_fact": "Mỗi ngày trái tim nhỏ bé của bạn đập khoảng 100.000 lần mà không biết mệt mỏi!",
		"color": Color("#FF6B8B"),
		"pos": Vector2(0.06, -0.32),
		"hint": "Nằm giữa ngực, hơi lệch về phía bên trái (phía phải màn hình).",
		"puzzle_radius": 0.13,
	},
	"lungs": {
		"id": "lungs",
		"name": "Hai lá phổi",
		"zone": "oxygen_world",
		"location": "Hai bên trong lồng ngực, bao bọc quanh tim",
		"function": "Trao đổi khí: đưa oxy từ không khí vào máu và thải khí cacbonic (CO2) ra ngoài.",
		"fun_fact": "Lá phổi trái hơi nhỏ hơn lá phổi phải một chút để nhường chỗ cho trái tim!",
		"color": Color("#FCA5A5"),
		"pos": Vector2(0.0, -0.36),
		"hint": "Gồm hai lá lớn nằm đối xứng hai bên lồng ngực.",
		"puzzle_radius": 0.18,
	},
	"blood_vessels": {
		"id": "blood_vessels",
		"name": "Mạch máu",
		"zone": "oxygen_world",
		"location": "Phân nhánh tỏa khắp toàn bộ cơ thể",
		"function": "Vận chuyển máu mang oxy, chất dinh dưỡng đến tế bào và mang chất thải về cơ quan lọc.",
		"fun_fact": "Nếu nối tất cả mạch máu trong cơ thể thành một đường thẳng, nó có thể quấn quanh Trái Đất hơn 2 vòng!",
		"color": Color("#EF4444"),
		"pos": Vector2(-0.34, -0.10),
		"hint": "Mạng lưới ống dẫn chạy khắp tay, chân và thân mình.",
		"puzzle_radius": 0.15,
	},
	# --- Food Factory (7) ---
	"mouth": {
		"id": "mouth",
		"name": "Miệng",
		"zone": "food_factory",
		"location": "Phần dưới của khuôn mặt",
		"function": "Nghiền nhỏ thức ăn bằng răng và trộn với nước bọt để bắt đầu quá trình tiêu hóa.",
		"fun_fact": "Mỗi ngày tuyến nước bọt tiết ra khoảng 1 đến 1,5 lít nước bọt giúp bạn nhai nuốt dễ dàng!",
		"color": Color("#FB7185"),
		"pos": Vector2(0.0, -0.60),
		"hint": "Cửa ngõ đầu tiên nơi thức ăn đi vào cơ thể.",
		"puzzle_radius": 0.12,
	},
	"esophagus": {
		"id": "esophagus",
		"name": "Thực quản",
		"zone": "food_factory",
		"location": "Ống dẫn nối từ họng/miệng xuống dạ dày",
		"function": "Đẩy thức ăn đã nhai xuống dạ dày nhờ các nhịp co bóp đều đặn (nhu động).",
		"fun_fact": "Nhờ nhu động thực quản, bạn vẫn có thể nuốt thức ăn ngay cả khi… trồng cây chuối!",
		"color": Color("#FDBA74"),
		"pos": Vector2(0.0, -0.44),
		"hint": "Ống thẳng đứng ở cổ và ngực nối từ miệng xuống dạ dày.",
		"puzzle_radius": 0.12,
	},
	"liver": {
		"id": "liver",
		"name": "Gan",
		"zone": "food_factory",
		"location": "Phía trên bên phải ổ bụng, ngay dưới lồng ngực",
		"function": "Tiết ra dịch mật giúp tiêu hóa chất béo, dự trữ năng lượng và lọc bỏ chất độc hại.",
		"fun_fact": "Gan là cơ quan nội tạng lớn nhất trong cơ thể và có khả năng tự tái tạo kỳ diệu!",
		"color": Color("#C27C68"),
		"pos": Vector2(-0.14, -0.14),
		"hint": "Cơ quan màu nâu đỏ nằm ở phía trên bên phải bụng (bên trái màn hình).",
		"puzzle_radius": 0.13,
	},
	"stomach": {
		"id": "stomach",
		"name": "Dạ dày",
		"zone": "food_factory",
		"location": "Phía trên bên trái ổ bụng, nối sau thực quản",
		"function": "Co bóp và tiết dịch vị axit để nhào trộn, phân hủy thức ăn thành dạng lỏng.",
		"fun_fact": "Lớp niêm mạc dạ dày tự làm mới sau vài ngày để không bị chính dịch vị của mình làm tổn thương!",
		"color": Color("#FBBF24"),
		"pos": Vector2(0.11, -0.12),
		"hint": "Cơ quan hình chữ J nằm dưới lồng ngực phía bên trái (bên phải màn hình).",
		"puzzle_radius": 0.13,
	},
	"pancreas": {
		"id": "pancreas",
		"name": "Tụy",
		"zone": "food_factory",
		"location": "Nằm phía sau dạ dày, ngang vùng bụng trên",
		"function": "Tiết enzyme giúp tiêu hóa tinh bột, đạm, béo và tiết insulin để điều hòa đường huyết.",
		"fun_fact": "Tụy có hình dạng giống một chiếc lá nhỏ nhưng lại là trợ thủ không thể thiếu của ruột non!",
		"color": Color("#FDE047"),
		"pos": Vector2(0.03, -0.01),
		"hint": "Cơ quan nhỏ hình chiếc lá nằm ngay phía sau/dưới dạ dày.",
		"puzzle_radius": 0.12,
	},
	"small_intestine": {
		"id": "small_intestine",
		"name": "Ruột non",
		"zone": "food_factory",
		"location": "Nằm cuộn tròn ở trung tâm ổ bụng",
		"function": "Hấp thụ phần lớn chất dinh dưỡng từ thức ăn đã tiêu hóa để đưa vào máu.",
		"fun_fact": "Ruột non của người lớn có thể dài tới khoảng 6–7 mét, cuộn gọn khéo léo trong bụng!",
		"color": Color("#F9A8D4"),
		"pos": Vector2(0.0, 0.13),
		"hint": "Đoạn ruột cuộn ngoằn ngoèo nằm ở chính giữa bụng.",
		"puzzle_radius": 0.14,
	},
	"large_intestine": {
		"id": "large_intestine",
		"name": "Ruột già",
		"zone": "food_factory",
		"location": "Bao quanh phía ngoài ruột non trong ổ bụng",
		"function": "Hấp thụ nước, muối khoáng còn lại và hình thành phân để thải ra ngoài.",
		"fun_fact": "Bên trong ruột già có hàng nghìn tỷ vi khuẩn có lợi giúp bảo vệ sức khỏe của bạn!",
		"color": Color("#D97706"),
		"pos": Vector2(0.0, 0.25),
		"hint": "Khung ống to bao bọc xung quanh ruột non ở phần bụng dưới.",
		"puzzle_radius": 0.15,
	},
	# --- Filter Station (3) ---
	"left_kidney": {
		"id": "left_kidney",
		"name": "Thận trái",
		"zone": "filter_station",
		"location": "Phía sau ổ bụng bên trái, ngang vùng thắt lưng",
		"function": "Lọc máu liên tục để loại bỏ chất thải, cân bằng nước và tạo thành nước tiểu.",
		"fun_fact": "Hai quả thận lọc khoảng 180 lít máu mỗi ngày — tương đương một bồn tắm đầy!",
		"color": Color("#60A5FA"),
		"pos": Vector2(0.16, 0.04),
		"hint": "Quả thận nằm ở phía bên trái cơ thể (bên phải màn hình), ngang thắt lưng.",
		"puzzle_radius": 0.12,
	},
	"right_kidney": {
		"id": "right_kidney",
		"name": "Thận phải",
		"zone": "filter_station",
		"location": "Phía sau ổ bụng bên phải, hơi thấp hơn thận trái",
		"function": "Cùng với thận trái lọc bỏ độc tố trong máu, điều hòa muối và tạo nước tiểu.",
		"fun_fact": "Thận phải nằm thấp hơn thận trái một chút để nhường không gian cho lá gan ở phía trên!",
		"color": Color("#38BDF8"),
		"pos": Vector2(-0.16, 0.07),
		"hint": "Quả thận nằm ở phía bên phải cơ thể (bên trái màn hình), thấp hơn một chút.",
		"puzzle_radius": 0.12,
	},
	"bladder": {
		"id": "bladder",
		"name": "Bàng quang",
		"zone": "filter_station",
		"location": "Vùng bụng dưới, phía sau xương chậu",
		"function": "Chứa và tích trữ nước tiểu từ thận chuyển xuống qua niệu quản trước khi bài tiết.",
		"fun_fact": "Bàng quang có khả năng co giãn như một quả bóng nhỏ, chứa được khoảng 300–500 ml nước tiểu.",
		"color": Color("#93C5FD"),
		"pos": Vector2(0.0, 0.34),
		"hint": "Túi nhỏ hình cầu nằm thấp nhất ở vùng bụng dưới/hông.",
		"puzzle_radius": 0.13,
	},
	# --- Movement World (5) ---
	"skull": {
		"id": "skull",
		"name": "Hộp sọ",
		"zone": "movement_world",
		"location": "Phần xương bao quanh đầu",
		"function": "Che chở và bảo vệ não bộ cùng các cơ quan cảm giác như mắt, tai khỏi va đập.",
		"fun_fact": "Hộp sọ giống như chiếc mũ bảo hiểm tự nhiên cứng cáp nhất mà cơ thể sở hữu!",
		"color": Color("#E7E5E4"),
		"pos": Vector2(0.0, -0.76),
		"hint": "Khối xương tròn ở trên đỉnh đầu bảo vệ não bộ.",
		"puzzle_radius": 0.15,
	},
	"ribs": {
		"id": "ribs",
		"name": "Xương sườn",
		"zone": "movement_world",
		"location": "Bao quanh lồng ngực",
		"function": "Tạo thành chiếc lồng xương chắc chắn bảo vệ tim và hai lá phổi bên trong.",
		"fun_fact": "Hầu hết mọi người có 12 cặp xương sườn (tổng cộng 24 chiếc) uốn cong quanh ngực!",
		"color": Color("#F5F5F4"),
		"pos": Vector2(0.0, -0.32),
		"hint": "Các thanh xương cong tạo thành khung lồng ở phần ngực.",
		"puzzle_radius": 0.17,
	},
	"spine": {
		"id": "spine",
		"name": "Cột sống",
		"zone": "movement_world",
		"location": "Chạy dọc chính giữa lưng từ cổ xuống hông",
		"function": "Nâng đỡ toàn bộ thân trên, giúp cơ thể đứng thẳng, cúi gập và bảo vệ tủy sống.",
		"fun_fact": "Cột sống gồm 33 đốt xương nhỏ xếp chồng lên nhau giúp bạn uốn dẻo linh hoạt!",
		"color": Color("#D6D3D1"),
		"pos": Vector2(0.0, -0.05),
		"hint": "Trục xương thẳng gồm nhiều đốt xếp dọc chính giữa thân mình.",
		"puzzle_radius": 0.14,
	},
	"pelvis": {
		"id": "pelvis",
		"name": "Xương chậu",
		"zone": "movement_world",
		"location": "Vùng hông, nối cột sống với hai chân",
		"function": "Nâng đỡ phần thân trên, bảo vệ bàng quang và giúp hai chân vận động vững vàng.",
		"fun_fact": "Xương chậu có hình dáng như một chiếc cánh bướm hoặc chiếc chậu lớn rất vững chắc!",
		"color": Color("#E5E7EB"),
		"pos": Vector2(0.0, 0.28),
		"hint": "Khung xương rộng hình cánh bướm ở vùng hông.",
		"puzzle_radius": 0.16,
	},
	"muscles": {
		"id": "muscles",
		"name": "Cơ bắp",
		"zone": "movement_world",
		"location": "Bám quanh khung xương ở tay, chân, thân mình",
		"function": "Co và giãn để kéo xương di chuyển, giúp cơ thể chạy nhảy, nâng đồ vật và mỉm cười.",
		"fun_fact": "Cơ thể bạn có hơn 600 cơ bắp! Ngay cả khi bạn cười cũng cần tới hàng chục cơ trên mặt.",
		"color": Color("#F87171"),
		"pos": Vector2(0.35, -0.10),
		"hint": "Các bó cơ bám dọc hai bên cánh tay và đùi để tạo sức mạnh.",
		"puzzle_radius": 0.16,
	},
}

# Các thử thách Thám tử cơ quan (Organ Detective) cho từng khu vực
const DETECTIVE_TASKS := {
	"brain_zone": [
		{"target": "brain", "clue": "Cơ quan mềm nằm trong hộp sọ, giúp bạn suy nghĩ, học bài và ghi nhớ tên bạn bè.", "options": ["brain", "spinal_cord", "heart", "skull"]},
		{"target": "spinal_cord", "clue": "Dải dây thần kinh chạy dọc lưng, truyền lệnh nhanh như tia chớp và tạo phản xạ rụt tay.", "options": ["spinal_cord", "esophagus", "spine", "brain"]},
		{"target": "brain", "clue": "Chiếm chỉ 2% cân nặng nhưng dùng tới 20% năng lượng để điều khiển mọi hoạt động cơ thể.", "options": ["lungs", "brain", "stomach", "liver"]},
	],
	"oxygen_world": [
		{"target": "heart", "clue": "Cơ quan không biết mệt mỏi, đập khoảng 100.000 lần mỗi ngày để bơm máu đi khắp nơi.", "options": ["heart", "lungs", "stomach", "bladder"]},
		{"target": "lungs", "clue": "Hai lá xốp hồng hào nằm hai bên ngực, lấy khí oxy vào máu và thải CO2 ra ngoài.", "options": ["left_kidney", "lungs", "liver", "heart"]},
		{"target": "blood_vessels", "clue": "Mạng lưới ống dẫn dài hàng nghìn km vận chuyển máu giàu oxy tới từng ngón tay, ngón chân.", "options": ["blood_vessels", "esophagus", "spinal_cord", "small_intestine"]},
	],
	"food_factory": [
		{"target": "mouth", "clue": "Cửa ngõ đầu tiên dùng răng để nghiền thức ăn và nước bọt để làm mềm.", "options": ["mouth", "stomach", "esophagus", "liver"]},
		{"target": "stomach", "clue": "Túi hình chữ J biết co bóp và tiết dịch vị axit để nhào trộn thức ăn.", "options": ["pancreas", "stomach", "bladder", "large_intestine"]},
		{"target": "liver", "clue": "Cơ quan nội tạng lớn nhất, tiết mật giúp tiêu hóa chất béo và lọc chất độc.", "options": ["liver", "heart", "right_kidney", "pancreas"]},
		{"target": "small_intestine", "clue": "Đoạn ống cuộn tròn dài 6–7m, chịu trách nhiệm hấp thụ phần lớn chất dinh dưỡng.", "options": ["small_intestine", "large_intestine", "esophagus", "blood_vessels"]},
		{"target": "large_intestine", "clue": "Bao quanh ruột non, hút nước còn lại và tạo hình chất thải để đưa ra ngoài.", "options": ["large_intestine", "small_intestine", "stomach", "pancreas"]},
	],
	"filter_station": [
		{"target": "left_kidney", "clue": "Quả thận hình hạt đậu bên trái thắt lưng, lọc máu liên tục suốt ngày đêm.", "options": ["left_kidney", "bladder", "heart", "stomach"]},
		{"target": "right_kidney", "clue": "Quả thận nằm phía bên phải, hơi thấp hơn một chút vì nhường chỗ cho lá gan.", "options": ["right_kidney", "liver", "lungs", "bladder"]},
		{"target": "bladder", "clue": "Chiếc túi co giãn ở bụng dưới, chứa nước tiểu từ thận chảy xuống trước khi bài tiết.", "options": ["bladder", "stomach", "left_kidney", "pelvis"]},
	],
	"movement_world": [
		{"target": "skull", "clue": "Chiếc 'mũ bảo hiểm' tự nhiên cứng cáp bao bọc và bảo vệ não bộ.", "options": ["skull", "ribs", "pelvis", "brain"]},
		{"target": "ribs", "clue": "12 cặp xương cong tạo thành chiếc lồng vững chắc bảo vệ tim và phổi.", "options": ["ribs", "spine", "pelvis", "lungs"]},
		{"target": "spine", "clue": "Gồm 33 đốt xương xếp dọc giữa lưng, nâng đỡ cơ thể và che chở cho tủy sống.", "options": ["spine", "spinal_cord", "ribs", "skull"]},
		{"target": "muscles", "clue": "Có hơn 600 bó bám vào xương, co giãn để giúp bạn chạy nhảy và mỉm cười.", "options": ["muscles", "blood_vessels", "pelvis", "spine"]},
	],
}

# Các quá trình sinh học cho chế độ How It Works (Sắp xếp trình tự & Nối thành phần)
const PROCESS_FLOWS := {
	"brain_zone": {
		"title": "Phản xạ thần kinh khi chạm vật nóng",
		"mode_hint": "Sắp xếp các bước theo đúng thứ tự xảy ra:",
		"steps": [
			{"label": "Da tiếp nhận nhiệt nóng", "organ": "muscles", "explain": "Các thụ thể ở da phát hiện cảm giác nóng rát và phát tín hiệu cảnh báo."},
			{"label": "Truyền qua tủy sống", "organ": "spinal_cord", "explain": "Tín hiệu chạy cực nhanh về tủy sống để kích hoạt phản xạ tự vệ tức thì."},
			{"label": "Báo lên não bộ", "organ": "brain", "explain": "Não bộ nhận thông tin để bạn ý thức được cảm giác nóng và ghi nhớ bài học."},
			{"label": "Ra lệnh rụt tay lại", "organ": "muscles", "explain": "Tín hiệu vận động làm cơ tay co lại, kéo tay ra khỏi vật nóng an toàn."},
		],
	},
	"oxygen_world": {
		"title": "Hành trình oxy đi nuôi cơ thể",
		"mode_hint": "Nối và sắp xếp đúng đường đi của oxy và máu:",
		"steps": [
			{"label": "Hít không khí giàu oxy", "organ": "mouth", "explain": "Không khí đi qua mũi/miệng xuống khí quản để tiến vào lồng ngực."},
			{"label": "Hai lá phổi trao đổi khí", "organ": "lungs", "explain": "Phổi đưa khí oxy vào máu và đẩy khí CO2 thải ra ngoài khi bạn thở ra."},
			{"label": "Tim bơm máu giàu oxy", "organ": "heart", "explain": "Trái tim co bóp mạnh mẽ để đẩy dòng máu đỏ tươi mang oxy rời khỏi tim."},
			{"label": "Mạch máu đưa oxy tới tế bào", "organ": "blood_vessels", "explain": "Mạng lưới mạch máu phân phối oxy và dưỡng chất đến khắp tay, chân và cơ quan."},
		],
	},
	"food_factory": {
		"title": "Đường đi của thức ăn trong hệ tiêu hóa",
		"mode_hint": "Sắp xếp dây chuyền tiêu hóa từ đầu đến cuối:",
		"steps": [
			{"label": "Miệng nhai & trộn nước bọt", "organ": "mouth", "explain": "Răng nghiền nhỏ thức ăn và nước bọt bắt đầu phân giải tinh bột."},
			{"label": "Thực quản đẩy thức ăn xuống", "organ": "esophagus", "explain": "Các đợt co bóp nhịp nhàng đưa viên thức ăn xuống thẳng dạ dày."},
			{"label": "Dạ dày nhào trộn bằng dịch vị", "organ": "stomach", "explain": "Thức ăn được nghiền nhuyễn và phân hủy thành dạng sệt giàu dưỡng chất."},
			{"label": "Ruột non hấp thụ dưỡng chất", "organ": "small_intestine", "explain": "Với sự hỗ trợ của gan và tụy, ruột non hút gần hết chất dinh dưỡng vào máu."},
			{"label": "Ruột già hấp thụ nước", "organ": "large_intestine", "explain": "Nước còn lại được thu hồi, phần bã tạo thành phân để thải ra ngoài."},
		],
	},
	"filter_station": {
		"title": "Đường đi của nước tiểu",
		"mode_hint": "Nối và sắp xếp đúng hành trình bài tiết:",
		"steps": [
			{"label": "Thận lọc máu tạo nước tiểu", "organ": "left_kidney", "explain": "Hai quả thận lọc sạch chất thải và nước thừa từ máu để tạo nước tiểu."},
			{"label": "Niệu quản dẫn nước tiểu xuống", "organ": "right_kidney", "explain": "Hai ống nhỏ gọi là niệu quản dẫn nước tiểu chảy từ thận xuống vùng bụng dưới."},
			{"label": "Bàng quang tích trữ nước tiểu", "organ": "bladder", "explain": "Bàng quang co giãn để giữ nước tiểu cho tới khi cơ thể sẵn sàng đi vệ sinh."},
			{"label": "Niệu đạo bài tiết ra ngoài", "organ": "bladder", "explain": "Nước tiểu đi qua niệu đạo để thoát khỏi cơ thể, giữ máu luôn sạch sẽ."},
		],
	},
	"movement_world": {
		"title": "Sự phối hợp giữa xương và cơ",
		"mode_hint": "Sắp xếp đúng quá trình để cơ thể thực hiện một cú vẫy tay:",
		"steps": [
			{"label": "Não bộ phát lệnh vận động", "organ": "brain", "explain": "Khi bạn muốn vẫy tay, não bộ gửi tín hiệu điều khiển xuống cánh tay."},
			{"label": "Cơ bắp nhận lệnh và co lại", "organ": "muscles", "explain": "Các bó cơ tay co ngắn lại và tạo ra lực kéo vững chắc."},
			{"label": "Cơ kéo xương qua khớp", "organ": "spine", "explain": "Gân nối cơ với xương truyền lực kéo, còn khung xương làm điểm tựa vững chãi."},
			{"label": "Cánh tay chuyển động linh hoạt", "organ": "ribs", "explain": "Nhờ xương và cơ phối hợp nhịp nhàng, bạn có thể vẫy tay, viết bài, chạy nhảy!"},
		],
	},
}

# Đúng 40 câu hỏi trắc nghiệm (8 câu mỗi khu vực)
const QUIZ_QUESTIONS := {
	"brain_zone": [
		{"q": "Cơ quan nào được ví như 'trung tâm điều khiển' mọi hoạt động của cơ thể?", "options": ["Não bộ", "Tim", "Dạ dày", "Phổi"], "answer": 0, "explain": "Não bộ điều khiển suy nghĩ, cảm xúc, trí nhớ và phối hợp các hoạt động của cơ thể."},
		{"q": "Não bộ được bảo vệ bởi bộ phận xương nào?", "options": ["Xương sườn", "Hộp sọ", "Xương chậu", "Cột sống"], "answer": 1, "explain": "Hộp sọ cứng cáp bao quanh và che chở cho não bộ khỏi va chạm."},
		{"q": "Tủy sống nằm ở đâu trong cơ thể người?", "options": ["Trong lồng ngực", "Trong cánh tay", "Bên trong cột sống", "Bên trong ổ bụng"], "answer": 2, "explain": "Tủy sống chạy dọc bên trong cột sống từ cổ xuống vùng thắt lưng."},
		{"q": "Chức năng chính của tủy sống là gì?", "options": ["Bơm máu đi khắp cơ thể", "Truyền tín hiệu thần kinh và điều khiển phản xạ", "Tiêu hóa thức ăn", "Lọc chất thải trong máu"], "answer": 1, "explain": "Tủy sống là cầu nối truyền tín hiệu giữa não bộ và cơ thể, đồng thời xử lý phản xạ nhanh."},
		{"q": "Khi vô tình chạm tay vào cốc nước nóng, bộ phận nào giúp tay rụt lại rất nhanh?", "options": ["Tủy sống", "Gan", "Bàng quang", "Dạ dày"], "answer": 0, "explain": "Tủy sống điều khiển phản xạ rụt tay tự vệ cực nhanh trước khi não kịp nhận biết rõ."},
		{"q": "Não bộ chiếm khoảng bao nhiêu phần trăm năng lượng của cơ thể?", "options": ["2%", "5%", "20%", "50%"], "answer": 2, "explain": "Dù chỉ nặng khoảng 2% cơ thể nhưng não bộ tiêu thụ tới 20% tổng năng lượng."},
		{"q": "Hệ thần kinh gồm hai bộ phận chính nào được khám phá trong Brain Zone?", "options": ["Tim và phổi", "Não bộ và tủy sống", "Gan và tụy", "Thận và bàng quang"], "answer": 1, "explain": "Não bộ và tủy sống hợp thành hệ thần kinh trung ương."},
		{"q": "Việc nào sau đây giúp bảo vệ não bộ khi đi xe đạp?", "options": ["Đội mũ bảo hiểm", "Ăn nhiều kẹo", "Thức khuya", "Uống ít nước"], "answer": 0, "explain": "Đội mũ bảo hiểm giúp giảm chấn thương bảo vệ hộp sọ và não bộ."},
	],
	"oxygen_world": [
		{"q": "Cơ quan nào có chức năng bơm máu đi khắp cơ thể?", "options": ["Hai lá phổi", "Tim", "Gan", "Thận"], "answer": 1, "explain": "Tim là chiếc máy bơm cơ học đưa máu giàu oxy và dưỡng chất đến mọi tế bào."},
		{"q": "Vai trò chính của hai lá phổi là gì?", "options": ["Tiêu hóa chất béo", "Trao đổi khí (lấy oxy, thải CO2)", "Tạo nước tiểu", "Điều khiển trí nhớ"], "answer": 1, "explain": "Phổi hấp thụ oxy từ không khí hít vào và thải khí CO2 khi thở ra."},
		{"q": "Bộ phận nào vận chuyển máu từ tim đến các cơ quan?", "options": ["Thực quản", "Mạch máu", "Tủy sống", "Ruột non"], "answer": 1, "explain": "Hệ thống mạch máu phân nhánh khắp cơ thể để dẫn truyền máu."},
		{"q": "Trái tim nằm ở vị trí nào trong lồng ngực?", "options": ["Chính giữa và lệch phải", "Chính giữa và hơi lệch trái", "Trong ổ bụng", "Dưới xương chậu"], "answer": 1, "explain": "Tim nằm giữa lồng ngực, hơi nghiêng sang phía bên trái."},
		{"q": "Vì sao lá phổi trái hơi nhỏ hơn lá phổi phải?", "options": ["Vì không dùng tới", "Để nhường chỗ cho tim", "Để chứa thức ăn", "Vì nằm gần thận"], "answer": 1, "explain": "Tim nằm hơi lệch trái nên lá phổi trái có khuyết tim nhỏ hơn một chút."},
		{"q": "Khi con người vận động chạy bộ mạnh, nhịp tim và nhịp thở thay đổi thế nào?", "options": ["Chậm lại", "Dừng lại", "Nhanh hơn để cung cấp thêm oxy", "Không thay đổi"], "answer": 2, "explain": "Cơ bắp cần nhiều oxy hơn khi vận động nên tim đập nhanh hơn và phổi thở gấp hơn."},
		{"q": "Hai hệ cơ quan phối hợp chặt chẽ trong Oxygen World là gì?", "options": ["Hô hấp và tuần hoàn", "Tiêu hóa và bài tiết", "Xương và cơ", "Thần kinh và tiêu hóa"], "answer": 0, "explain": "Phổi (hô hấp) lấy oxy, còn tim và mạch máu (tuần hoàn) đưa oxy đi khắp cơ thể."},
		{"q": "Loại khí nào cơ thể cần hít vào để tạo năng lượng cho tế bào?", "options": ["CO2", "Oxy (O2)", "Khói bụi", "Khí thải"], "answer": 1, "explain": "Oxy rất cần thiết để tế bào hô hấp và duy trì sự sống."},
	],
	"food_factory": [
		{"q": "Quá trình tiêu hóa thức ăn bắt đầu từ cơ quan nào?", "options": ["Dạ dày", "Miệng", "Ruột non", "Gan"], "answer": 1, "explain": "Tại miệng, răng nghiền nhỏ thức ăn và nước bọt bắt đầu phân giải tinh bột."},
		{"q": "Ống dẫn đưa thức ăn từ miệng xuống dạ dày gọi là gì?", "options": ["Mạch máu", "Thực quản", "Niệu quản", "Cột sống"], "answer": 1, "explain": "Thực quản co bóp đẩy thức ăn từ miệng xuống dạ dày."},
		{"q": "Dạ dày tiêu hóa thức ăn chủ yếu bằng cách nào?", "options": ["Hút nước", "Co bóp và tiết dịch vị axit", "Bơm máu", "Lọc độc tố"], "answer": 1, "explain": "Dạ dày nhào trộn thức ăn với dịch vị axit để làm mềm và phân hủy thức ăn."},
		{"q": "Cơ quan nào hấp thụ phần lớn chất dinh dưỡng từ thức ăn?", "options": ["Ruột non", "Ruột già", "Thực quản", "Tụy"], "answer": 0, "explain": "Ruột non có diện tích tiếp xúc lớn để hấp thụ dưỡng chất đưa vào máu."},
		{"q": "Chức năng chính của ruột già là gì?", "options": ["Nhai thức ăn", "Hấp thụ nước và hình thành phân", "Tiết dịch mật", "Bơm máu"], "answer": 1, "explain": "Ruột già thu hồi nước và khoáng chất còn lại rồi tạo thành phân."},
		{"q": "Gan giúp ích gì cho quá trình tiêu hóa?", "options": ["Tiết dịch mật giúp tiêu hóa chất béo", "Hít khí oxy", "Bảo vệ não bộ", "Chứa nước tiểu"], "answer": 0, "explain": "Gan sản xuất dịch mật để nhũ tương hóa chất béo và còn lọc độc tố cho cơ thể."},
		{"q": "Tụy đóng vai trò nào sau đây?", "options": ["Tiết enzyme tiêu hóa và điều hòa đường huyết", "Bơm máu qua phổi", "Tạo phản xạ ở tay", "Nâng đỡ đầu"], "answer": 0, "explain": "Tụy tiết enzyme tiêu hóa thức ăn và hormone insulin ổn định đường trong máu."},
		{"q": "Thứ tự đúng của đường đi thức ăn là gì?", "options": ["Miệng → Dạ dày → Thực quản → Ruột", "Miệng → Thực quản → Dạ dày → Ruột non → Ruột già", "Thực quản → Miệng → Ruột già → Dạ dày", "Dạ dày → Ruột già → Ruột non → Miệng"], "answer": 1, "explain": "Thức ăn đi lần lượt: Miệng → Thực quản → Dạ dày → Ruột non → Ruột già."},
	],
	"filter_station": [
		{"q": "Cơ quan chính có nhiệm vụ lọc máu và tạo nước tiểu là gì?", "options": ["Tim", "Hai quả thận", "Phổi", "Gan"], "answer": 1, "explain": "Hai quả thận đóng vai trò như trạm lọc tinh vi làm sạch máu mỗi ngày."},
		{"q": "Nước tiểu từ thận đi xuống bàng quang qua bộ phận nào?", "options": ["Thực quản", "Niệu quản", "Mạch máu", "Tủy sống"], "answer": 1, "explain": "Hai ống niệu quản dẫn nước tiểu từ mỗi quả thận xuống bàng quang."},
		{"q": "Vai trò chính của bàng quang là gì?", "options": ["Chứa và tích trữ nước tiểu", "Hấp thụ dinh dưỡng", "Trao đổi khí oxy", "Sản xuất dịch mật"], "answer": 0, "explain": "Bàng quang là túi cơ co giãn để lưu trữ nước tiểu tạm thời."},
		{"q": "Người bình thường có mấy quả thận?", "options": ["1 quả", "2 quả", "3 quả", "4 quả"], "answer": 1, "explain": "Cơ thể người có 2 quả thận: thận trái và thận phải nằm đối xứng vùng thắt lưng."},
		{"q": "Vì sao thận phải thường nằm thấp hơn thận trái một chút?", "options": ["Vì gần tim", "Để nhường chỗ cho gan phía trên", "Vì gần dạ dày", "Vì nhỏ hơn"], "answer": 1, "explain": "Lá gan lớn nằm ở phía trên bên phải ổ bụng nên đẩy thận phải hơi thấp xuống."},
		{"q": "Thói quen nào sau đây tốt nhất cho sức khỏe của thận?", "options": ["Uống đủ nước sạch mỗi ngày", "Nhịn đi vệ sinh lâu", "Ăn thật nhiều muối", "Chỉ uống nước ngọt có ga"], "answer": 0, "explain": "Uống đủ nước giúp thận lọc chất thải dễ dàng và phòng ngừa sỏi thận."},
		{"q": "Đường đi đúng của nước tiểu là gì?", "options": ["Bàng quang → Thận → Niệu đạo", "Thận → Niệu quản → Bàng quang → Niệu đạo", "Thận → Thực quản → Bàng quang", "Dạ dày → Thận → Bàng quang"], "answer": 1, "explain": "Nước tiểu đi từ Thận → Niệu quản → Bàng quang → Niệu đạo để thải ra ngoài."},
		{"q": "Hệ tiết niệu giúp cơ thể duy trì điều gì?", "options": ["Cân bằng nước và loại bỏ chất thải lỏng", "Tạo ra giọng nói", "Ghi nhớ từ vựng", "Nâng đỡ đầu"], "answer": 0, "explain": "Hệ tiết niệu lọc bỏ chất thải hòa tan và giữ cân bằng nước, muối khoáng."},
	],
	"movement_world": [
		{"q": "Bộ phận xương nào có nhiệm vụ bảo vệ tim và hai lá phổi?", "options": ["Hộp sọ", "Xương sườn", "Xương chậu", "Xương ngón tay"], "answer": 1, "explain": "Xương sườn tạo thành lồng ngực vững chắc che chở tim và phổi."},
		{"q": "Trục xương chạy dọc chính giữa lưng nâng đỡ thân trên là gì?", "options": ["Cột sống", "Hộp sọ", "Xương sườn", "Cơ bắp"], "answer": 0, "explain": "Cột sống gồm 33 đốt xương giúp nâng đỡ cơ thể và bảo vệ tủy sống."},
		{"q": "Hộp sọ bảo vệ cơ quan quan trọng nào?", "options": ["Tim", "Dạ dày", "Não bộ", "Thận"], "answer": 2, "explain": "Hộp sọ giống như chiếc mũ bảo hiểm tự nhiên bảo vệ não bộ."},
		{"q": "Cơ quan nào trực tiếp co giãn để tạo ra lực giúp cơ thể chuyển động?", "options": ["Cơ bắp", "Hộp sọ", "Bàng quang", "Gan"], "answer": 0, "explain": "Cơ bắp co và giãn kéo các đoạn xương chuyển động qua khớp."},
		{"q": "Xương chậu nằm ở khu vực nào của cơ thể?", "options": ["Phần đầu", "Phần ngực", "Vùng hông", "Phần cánh tay"], "answer": 2, "explain": "Xương chậu ở vùng hông, nâng đỡ thân trên và nối với hai chân."},
		{"q": "Để thực hiện các hoạt động chạy nhảy, hệ xương phối hợp với hệ nào?", "options": ["Hệ cơ", "Hệ tiết niệu", "Hệ tiêu hóa", "Hệ hô hấp"], "answer": 0, "explain": "Hệ xương tạo khung đòn bẩy, còn hệ cơ kéo xương để tạo chuyển động."},
		{"q": "Thói quen nào giúp bảo vệ cột sống và giúp xương chắc khỏe?", "options": ["Ngồi đúng tư thế và tập thể dục", "Cúi gập lưng khi học suốt ngày", "Lười vận động", "Đeo cặp sách lệch một bên vai"], "answer": 0, "explain": "Ngồi thẳng lưng, vận động hợp lý và ăn đủ canxi giúp hệ xương khỏe mạnh."},
		{"q": "Vai trò chính của hệ xương KHÔNG bao gồm điều nào sau đây?", "options": ["Nâng đỡ cơ thể", "Tạo hình dáng cơ thể", "Bảo vệ các cơ quan quan trọng", "Trực tiếp tiêu hóa thức ăn"], "answer": 3, "explain": "Tiêu hóa thức ăn là nhiệm vụ của hệ tiêu hóa, không phải hệ xương."},
	],
}

# Hệ thống cấp độ đúng theo thiết kế
const LEVELS := [
	{"min": 0, "max": 99, "title": "Beginner", "vi": "Người mới", "color": Color("#94A3B8")},
	{"min": 100, "max": 299, "title": "Explorer", "vi": "Nhà khám phá", "color": Color("#38BDF8")},
	{"min": 300, "max": 599, "title": "Researcher", "vi": "Nhà nghiên cứu", "color": Color("#8B5CF6")},
	{"min": 600, "max": 999, "title": "Expert", "vi": "Chuyên gia", "color": Color("#F59E0B")},
	{"min": 1000, "max": 999999, "title": "Master", "vi": "Bậc thầy", "color": Color("#EC4899")},
]

# 5 huy hiệu thành tựu
const ACHIEVEMENTS := [
	{
		"id": "first_zone",
		"title": "Bước chân đầu tiên",
		"desc": "Hoàn thành khu vực khám phá đầu tiên.",
		"color": Color("#A8E6CF"),
		"icon": "star",
	},
	{
		"id": "all_organs",
		"title": "Bách khoa sống",
		"desc": "Khám phá đầy đủ tất cả 20 cơ quan và bộ phận.",
		"color": Color("#FFD6A5"),
		"icon": "book",
	},
	{
		"id": "puzzle_master",
		"title": "Bậc thầy lắp ghép",
		"desc": "Hoàn thành thử thách Ghép cơ quan ở cả 5 khu vực.",
		"color": Color("#D5BAFF"),
		"icon": "puzzle",
	},
	{
		"id": "quiz_scholar",
		"title": "Học giả thông thái",
		"desc": "Trả lời đúng từ 20 câu hỏi trắc nghiệm trở lên.",
		"color": Color("#A0D2F7"),
		"icon": "brain",
	},
	{
		"id": "complete_body",
		"title": "Hoàn thiện cơ thể",
		"desc": "Hoàn thành toàn bộ 5 khu vực và lắp đầy mô hình cơ thể người!",
		"color": Color("#FFB3C6"),
		"icon": "trophy",
	},
]


func get_level_info(score: int) -> Dictionary:
	for lv in LEVELS:
		if score >= lv["min"] and score <= lv["max"]:
			return lv
	return LEVELS[0]


func get_next_level_score(score: int) -> int:
	for lv in LEVELS:
		if score < lv["min"]:
			return lv["min"]
	return 1000


func get_organs_in_zone(zone_id: String) -> Array:
	if ZONES.has(zone_id):
		return ZONES[zone_id]["organs"]
	return []


func get_all_quiz_questions() -> Array:
	var all_q: Array = []
	for zid in ZONE_ORDER:
		for q in QUIZ_QUESTIONS[zid]:
			var copy: Dictionary = (q as Dictionary).duplicate()
			copy["zone"] = zid
			all_q.append(copy)
	return all_q


func get_total_organ_count() -> int:
	return ORGANS.size()
