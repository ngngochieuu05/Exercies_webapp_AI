/// Bản dịch cho các video bài tập. Khóa là ID ổn định của nguồn.
class ExerciseVideoVi {
  const ExerciseVideoVi(this.name, this.cues);

  final String name;
  final List<String> cues;
}

const exerciseVideosVi = <String, ExerciseVideoVi>{
  'ym-bench-press': ExerciseVideoVi('Đẩy tạ đòn trên ghế phẳng', [
    'Giữ hai bả vai áp vào ghế.',
    'Hạ thanh đòn xuống có kiểm soát.',
    'Đẩy lên, không bật nảy thanh đòn.',
  ]),
  'ym-deadlift': ExerciseVideoVi('Deadlift với tạ đòn', [
    'Giữ thanh đòn sát chân.',
    'Siết cơ bụng trước khi nâng.',
    'Đứng thẳng, không ngả lưng ra sau.',
  ]),
  'ym-kettlebell-swing': ExerciseVideoVi('Vung tạ chuông', [
    'Gập hông và giữ lưng thẳng.',
    'Dùng lực đẩy hông đưa tạ ra trước.',
    'Để tạ vung về sau có kiểm soát.',
  ]),
  'ym-hammer-curl': ExerciseVideoVi('Cuốn tạ đơn kiểu búa', [
    'Giữ hai lòng bàn tay hướng vào nhau.',
    'Giữ khuỷu tay gần thân.',
    'Hạ tạ xuống chậm.',
  ]),
  'c01': ExerciseVideoVi('Đẩy tạ đơn trên ghế phẳng', [
    'Đẩy tạ từ giữa ngực, giữ cổ tay thẳng hàng với khuỷu tay.',
    'Ép bả vai sát vào ghế.',
    'Hạ tạ trong hai giây rồi đẩy lên, không bật nảy.',
  ]),
  'c02': ExerciseVideoVi('Đẩy tạ đòn trên ghế dốc lên', [
    'Chỉnh ghế nghiêng 30–45 độ.',
    'Hạ thanh đòn chạm phần ngực trên.',
    'Đẩy thanh đòn lên và hơi lùi về phía đầu.',
  ]),
  'c03': ExerciseVideoVi('Đẩy tạ đơn trên bóng tập', [
    'Tựa đầu và lưng trên lên bóng, giữ hông ngang.',
    'Siết cơ mông để thân người tạo thành cầu thẳng.',
    'Đẩy tạ đơn lên phía trên ngực.',
  ]),
  'c04': ExerciseVideoVi('Nhúng xà tập ngực', [
    'Hơi nghiêng thân về phía trước.',
    'Hạ người đến khi vai thấp hơn khuỷu tay một chút.',
    'Đẩy người lên, tránh duỗi khóa cứng khuỷu tay.',
  ]),
  's01': ExerciseVideoVi('Đẩy tạ đòn qua đầu', [
    'Siết cơ bụng và cơ mông trước mỗi lần đẩy.',
    'Đẩy thanh đòn theo đường thẳng qua phía trước mặt.',
    'Kết thúc khi bắp tay ở cạnh tai.',
  ]),
  's02': ExerciseVideoVi('Nâng tạ đơn sang ngang', [
    'Giữ khuỷu tay hơi gập.',
    'Nâng đến ngang vai, dẫn động bằng khuỷu tay.',
    'Hạ tạ chậm, không vung người.',
  ]),
  's03': ExerciseVideoVi('Dang tay cáp tập vai sau', [
    'Gập hông về trước và giữ lưng thẳng.',
    'Dang hai tay rộng theo hình vòng cung.',
    'Dừng khi hai tay ngang vai.',
  ]),
  't01': ExerciseVideoVi('Đẩy tạ đòn tay hẹp trên ghế', [
    'Đặt hai tay rộng bằng vai.',
    'Giữ khuỷu tay sát thân.',
    'Hạ thanh đòn xuống ngực dưới rồi đẩy lên duỗi thẳng tay.',
  ]),
  't02': ExerciseVideoVi('Duỗi tay sau với thanh EZ trên ghế', [
    'Giữ bắp tay thẳng đứng.',
    'Hạ thanh đòn về phía trán.',
    'Chỉ duỗi khuỷu tay để đưa tạ lên.',
  ]),
  't03': ExerciseVideoVi('Nhúng xà có tạ tập tay sau', [
    'Giữ thân người thẳng đứng.',
    'Hạ người đến khi khuỷu tay gập khoảng 90 độ.',
    'Đẩy lên và siết cơ tay sau.',
  ]),
  'b01': ExerciseVideoVi('Cuốn tạ đòn đứng', [
    'Giữ khuỷu tay sát hai bên thân.',
    'Cuốn tạ lên mà không ngả người ra sau.',
    'Hạ tạ hết biên độ đến khi tay duỗi.',
  ]),
  'b02': ExerciseVideoVi('Cuốn tạ đơn trên ghế dốc', [
    'Để hai tay duỗi xuống phía sau thân.',
    'Cuốn tạ lên, giữ khuỷu tay cố định.',
    'Siết cơ ở đỉnh rồi hạ tạ chậm.',
  ]),
  'b03': ExerciseVideoVi('Cuốn tạ đơn kiểu búa trên ghế Scott', [
    'Cầm tạ theo kiểu trung lập, ngón cái hướng lên.',
    'Tì sát nách vào đệm ghế.',
    'Dừng trước khi cẳng tay dựng thẳng ở đỉnh động tác.',
  ]),
  'f01': ExerciseVideoVi('Cuốn cổ tay với tạ đòn khi ngồi', [
    'Đặt cẳng tay trên đùi, lòng bàn tay hướng lên.',
    'Để thanh đòn lăn xuống đầu ngón tay.',
    'Gập cổ tay lên và siết cơ cẳng tay.',
  ]),
  'f02': ExerciseVideoVi('Cuốn tạ EZ tay úp', [
    'Nắm tay úp ở phần thanh đòn có góc nghiêng.',
    'Giữ cổ tay trung lập khi cuốn tạ.',
    'Hạ tạ có kiểm soát.',
  ]),
  'f03': ExerciseVideoVi('Xách đĩa tạ bằng lực bóp ngón tay', [
    'Kẹp hai đĩa tạ với mặt nhẵn hướng ra ngoài.',
    'Đi những bước ngắn và giữ người thẳng.',
    'Đặt tạ xuống trước khi tay mất lực nắm.',
  ]),
  'r01': ExerciseVideoVi('Nhún vai với tạ đòn', [
    'Đứng thẳng, hai tay duỗi.',
    'Nâng vai về phía tai.',
    'Giữ một giây, không xoay vai.',
  ]),
  'r02': ExerciseVideoVi('Nhún vai với tạ đơn', [
    'Giữ tạ hai bên thân, lòng bàn tay hướng vào nhau.',
    'Nhún vai thẳng lên.',
    'Hạ vai xuống đến khi cơ được kéo giãn.',
  ]),
  'r03': ExerciseVideoVi('Kéo tạ đòn thẳng đứng', [
    'Nắm thanh đòn rộng hơn vai một chút.',
    'Dẫn bằng khuỷu tay khi kéo thanh đòn lên.',
    'Dừng ở ngang phần ngực dưới.',
  ]),
  'u01': ExerciseVideoVi('Kéo cáp ngang khi ngồi', [
    'Ngồi thẳng và hơi gập gối.',
    'Kéo tay cầm về phía xương sườn dưới.',
    'Khi đưa tay ra, để bả vai vươn về trước.',
  ]),
  'u02': ExerciseVideoVi('Kéo máy T-bar có đệm ngực', [
    'Giữ ngực áp vào đệm.',
    'Kéo khuỷu tay ra sau thân.',
    'Dừng và siết hai bả vai.',
  ]),
  'u03': ExerciseVideoVi('Kéo tạ đòn cúi người', [
    'Gập hông khoảng 45 độ, giữ lưng thẳng.',
    'Kéo thanh đòn về phía rốn.',
    'Hạ tạ mà vẫn giữ tư thế gập hông.',
  ]),
  'l01': ExerciseVideoVi('Kéo cáp xô trước ngực', [
    'Nắm thanh rộng hơn vai một chút.',
    'Kéo thanh xuống phần ngực trên.',
    'Kiểm soát thanh đòn suốt lúc đưa lên.',
  ]),
  'l02': ExerciseVideoVi('Hít xà đơn tay rộng', [
    'Bắt đầu từ tư thế treo người, tay duỗi.',
    'Kéo ngực về phía thanh xà.',
    'Hạ xuống hết biên độ sau mỗi lần.',
  ]),
  'l03': ExerciseVideoVi('Kéo cáp tay thẳng xuống', [
    'Giữ tay gần thẳng và hơi gập hông.',
    'Kéo thanh xuống đến đùi.',
    'Cảm nhận cơ xô làm việc thay vì cơ tay sau.',
  ]),
  'k01': ExerciseVideoVi('Nâng tay chân kiểu Superman', [
    'Nằm sấp và duỗi hai tay.',
    'Nâng hai tay và hai chân cùng lúc.',
    'Giữ ở vị trí cao nhất trong hai giây.',
  ]),
  'a01': ExerciseVideoVi('Gập bụng ngồi dậy', [
    'Cố định bàn chân và gập gối.',
    'Cuộn người lên từng đốt sống.',
    'Hạ người chậm xuống sàn.',
  ]),
  'a02': ExerciseVideoVi('Nâng hai chân khi nằm', [
    'Ép lưng dưới xuống sàn.',
    'Nâng hai chân thẳng lên đến vị trí thẳng đứng.',
    'Hạ chân xuống gần sàn nhưng không chạm sàn.',
  ]),
  'a03': ExerciseVideoVi('Gập bụng với đĩa tạ', [
    'Giữ đĩa tạ phía trên ngực.',
    'Cuộn phần xương sườn về phía hông.',
    'Thở mạnh ra ở đỉnh động tác.',
  ]),
  'o01': ExerciseVideoVi('Kéo cáp chéo lên khi quỳ', [
    'Quỳ thẳng và giữ hông hướng về trước.',
    'Kéo dây cáp chéo lên qua thân.',
    'Chống lại lực xoay khi đưa tay về.',
  ]),
  'o02': ExerciseVideoVi('Kéo cáp chéo xuống khi quỳ', [
    'Bắt đầu với tay cầm ở cao một bên.',
    'Kéo chéo xuống qua thân.',
    'Giữ hông hướng về phía trước.',
  ]),
  'o03': ExerciseVideoVi('Kéo cáp chéo lên ở tư thế chân trước chân sau', [
    'Đứng chân trước chân sau với khoảng cách hẹp.',
    'Kéo cáp chéo từ thấp lên cao qua thân.',
    'Giữ thăng bằng trên chân trước.',
  ]),
  'g01': ExerciseVideoVi('Đẩy hông với tạ đòn', [
    'Tựa lưng trên vào mép ghế, đặt thanh đòn trên hông.',
    'Đạp gót chân để duỗi hông hết biên độ.',
    'Thu cằm và giữ xương sườn hạ xuống ở đỉnh.',
  ]),
  'g02': ExerciseVideoVi('Duỗi lưng trên máy', [
    'Đặt đệm ngay dưới nếp gấp hông.',
    'Gập hông xuống, giữ lưng thẳng.',
    'Nâng lên đến khi cơ thể thành một đường thẳng.',
  ]),
  'g03': ExerciseVideoVi('Gập hông với tạ đòn trên vai', [
    'Đặt thanh đòn trên lưng trên, hơi gập gối.',
    'Đẩy hông ra sau đến khi thân gần song song sàn.',
    'Đứng thẳng lên bằng cách siết cơ mông.',
  ]),
  'q01': ExerciseVideoVi('Squat với tạ đòn sau vai', [
    'Siết thân trước khi hạ người.',
    'Giữ gối di chuyển theo hướng mũi chân.',
    'Đẩy người lên bằng toàn bộ bàn chân.',
  ]),
  'q02': ExerciseVideoVi('Đạp chân trên máy', [
    'Đặt hai chân rộng bằng vai ở giữa bàn đạp.',
    'Hạ xuống đến khi gối gập khoảng 90 độ.',
    'Không khóa cứng gối khi đạp lên.',
  ]),
  'q03': ExerciseVideoVi('Squat trên máy Hack', [
    'Áp lưng phẳng vào đệm.',
    'Hạ sâu có kiểm soát.',
    'Đẩy lên qua phần giữa bàn chân.',
  ]),
  'q04': ExerciseVideoVi('Squat dựa bóng vào tường', [
    'Đặt bóng giữa lưng dưới và tường.',
    'Hạ người xuống, để bóng lăn theo lưng.',
    'Đứng thẳng và siết cơ mông.',
  ]),
  'h01': ExerciseVideoVi('Deadlift chân gần thẳng với tạ đòn', [
    'Hơi gập gối và giữ thanh đòn sát chân.',
    'Gập hông đến khi cảm thấy cơ đùi sau căng rõ.',
    'Đẩy hông về trước để đứng lên.',
  ]),
  'h02': ExerciseVideoVi('Cuốn chân sau khi ngồi trên máy', [
    'Canh đầu gối thẳng với trục quay của máy.',
    'Cuốn đệm xuống dưới ghế.',
    'Đưa chân về chậm và duy trì lực căng.',
  ]),
  'h03': ExerciseVideoVi('Cuốn chân với bóng tập', [
    'Đặt gót chân lên bóng và nâng hông.',
    'Cuốn bóng về phía mông.',
    'Giữ hông cao suốt động tác.',
  ]),
  'h04': ExerciseVideoVi('Gập đùi sau kiểu Nordic', [
    'Quỳ và cố định cổ chân.',
    'Hạ thân về trước chậm nhất có thể.',
    'Chống tay xuống sàn rồi đẩy người trở lại.',
  ]),
  'v01': ExerciseVideoVi('Nhón bắp chân đứng trên máy', [
    'Đặt phần trước bàn chân trên mép bệ.',
    'Nhón lên cao nhất có thể.',
    'Hạ gót xuống để kéo giãn hết biên độ.',
  ]),
  'v02': ExerciseVideoVi('Nhón bắp chân ngồi trên máy', [
    'Đặt đệm sát phía trên đầu gối.',
    'Đẩy lên qua phần gốc ngón chân cái.',
    'Dừng một lúc ở vị trí kéo giãn.',
  ]),
  'v03': ExerciseVideoVi('Nhón bắp chân trên máy đạp chân', [
    'Chỉ đặt phần trước bàn chân lên bàn đạp.',
    'Giữ gối thẳng nhưng không khóa cứng.',
    'Di chuyển hết biên độ với nhịp chậm.',
  ]),
  'd01': ExerciseVideoVi('Khép đùi trên máy', [
    'Ngồi thẳng, lưng tựa vào đệm.',
    'Ép hai chân lại với nhau.',
    'Mở chân từ từ đến mức căng thoải mái.',
  ]),
  'd02': ExerciseVideoVi('Chùng chân ngang kết hợp vươn tay', [
    'Bước rộng sang bên và hạ hông về một chân.',
    'Vươn hai tay qua đầu.',
    'Đổi bên có kiểm soát.',
  ]),
  'd03': ExerciseVideoVi('Giữ squat sâu và mở hông', [
    'Hạ người vào tư thế squat sâu, giữ gót chạm sàn.',
    'Dùng khuỷu tay đẩy gối ra ngoài.',
    'Chuyển trọng lượng chậm từ bên này sang bên kia.',
  ]),
  'e02': ExerciseVideoVi('Dang hông bằng cáp', [
    'Gắn dây vào mặt ngoài cổ chân.',
    'Đưa chân sang bên mà không nghiêng người.',
    'Đưa chân về trong hai giây.',
  ]),
  'm01': ExerciseVideoVi('Đi bộ ôm gối kéo giãn hông', [
    'Nâng một cẳng chân và ôm về phía ngực.',
    'Nhón lên bằng chân đang đứng.',
    'Bước lên trước và đổi bên.',
  ]),
  'm02': ExerciseVideoVi('Xoay gối kiểu Fire Hydrant', [
    'Đặt hai tay dưới vai, hai gối dưới hông.',
    'Vẽ vòng tròn lớn bằng một đầu gối.',
    'Giữ thân người ổn định.',
  ]),
  'm03': ExerciseVideoVi('Kéo giãn bao khớp hông khi quỳ', [
    'Quỳ với một chân bắt chéo ra sau.',
    'Đẩy hông lùi ra sau và sang bên.',
    'Hít thở đều trong lúc kéo giãn.',
  ]),
  'z01': ExerciseVideoVi('Lăn giãn dải chậu chày', [
    'Nằm nghiêng trên con lăn.',
    'Lăn từ hông đến ngay phía trên đầu gối.',
    'Dừng ở điểm căng trong một nhịp thở.',
  ]),
  'z02': ExerciseVideoVi('Thả lỏng gan bàn chân bằng bóng', [
    'Đứng và đặt bóng dưới vòm bàn chân.',
    'Lăn nhẹ từ gót đến ngón chân.',
    'Dành thêm thời gian ở điểm nhạy cảm.',
  ]),
  'z03': ExerciseVideoVi('Thả lỏng lòng bàn tay bằng bóng', [
    'Đè bóng dưới lòng bàn tay trên mặt bàn.',
    'Lăn bóng theo vòng tròn nhỏ.',
    'Mở và khép các ngón tay khi lăn.',
  ]),
  'z04': ExerciseVideoVi('Thả lỏng cơ cổ bằng con lăn', [
    'Lăn dụng cụ dọc một bên cổ.',
    'Chỉ dùng lực nhẹ.',
    'Xoay đầu chậm trong lúc lăn.',
  ]),
};

const videoMusclesVi = <String, String>{
  'chest': 'ngực',
  'shoulders': 'vai',
  'triceps': 'tay sau',
  'biceps': 'tay trước',
  'forearm': 'cẳng tay',
  'traps': 'cơ cầu vai',
  'upperBack': 'lưng trên',
  'lats': 'cơ xô',
  'lowerBack': 'lưng dưới',
  'abs': 'bụng',
  'obliques': 'cơ bụng chéo',
  'glutes': 'mông',
  'quads': 'đùi trước',
  'hamstrings': 'đùi sau',
  'calves': 'bắp chân',
  'adductors': 'cơ khép đùi',
  'abductors': 'cơ dạng hông',
  'hipFlexors': 'cơ gập hông',
  'itBand': 'dải chậu chày',
  'plantar': 'gan bàn chân',
  'palmar': 'lòng bàn tay',
  'neck': 'cổ',
};

const videoEquipmentVi = <String, String>{
  'dumbbell': 'tạ đơn',
  'bench': 'ghế tập',
  'barbell': 'tạ đòn',
  'kettlebell': 'tạ chuông',
  'ball': 'bóng tập',
  'dipBars': 'xà kép',
  'cable': 'máy cáp',
  'ezBar': 'thanh EZ',
  'plate': 'đĩa tạ',
  'machine': 'máy tập',
  'pullupBar': 'xà đơn',
  'bodyweight': 'trọng lượng cơ thể',
  'roller': 'con lăn',
  'lacrosse': 'bóng massage',
};

const videoLevelsVi = <String, String>{
  'beginner': 'cơ bản',
  'intermediate': 'trung cấp',
  'advanced': 'nâng cao',
};
