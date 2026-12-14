import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';

/// 인터넷 좌석 고르기 (한 줄 5개, 하나만 선택)
class SeatChips extends StatelessWidget {
  const SeatChips({
    super.key,
    required this.seatCount,
    required this.selected,
    required this.onSelect,
    this.blocked = const {},
  });

  static const _columnCount = 5;

  final int seatCount;
  final int? selected; // 고른 좌석 번호 (없으면 null)
  final ValueChanged<int> onSelect;
  final Set<int> blocked; // 고장 나서 고를 수 없는 좌석 (회색 + 빗금, 눌리지 않음)

  @override
  Widget build(BuildContext context) {
    final seats = [for (var i = 1; i <= seatCount; i++) i];
    final rows = [
      for (var i = 0; i < seats.length; i += _columnCount)
        seats.skip(i).take(_columnCount).toList(),
    ];

    return Column(
      spacing: BubdongSpacing.s16, // Figma 줄 사이
      children: [for (final row in rows) _buildRow(row)],
    );
  }

  // 좌석 한 줄 (마지막 줄이 5개보다 적으면 빈칸으로 너비 맞춤)
  Widget _buildRow(List<int> row) {
    return Row(
      spacing: BubdongSpacing.s20, // Figma 버튼 사이
      children: [
        for (final seat in row)
          Expanded(
            child: blocked.contains(seat)
                ? _BrokenSeat(label: '$seat번')
                : BubdongButton(
                    label: '$seat번',
                    variant: seat == selected
                        ? BubdongButtonVariant.seatSelected
                        : BubdongButtonVariant.seat,
                    onPressed: () => onSelect(seat),
                  ),
          ),
        for (var i = row.length; i < _columnCount; i++)
          const Expanded(child: SizedBox.shrink()),
      ],
    );
  }
}

/// 고장 나서 고를 수 없는 좌석 (Figma 회색 버튼 + 빗금, 눌리지 않음)
class _BrokenSeat extends StatelessWidget {
  const _BrokenSeat({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64, // 좌석 버튼과 같은 높이
      decoration: BoxDecoration(
        color: BubdongColors.seatBrokenBg,
        borderRadius: BubdongRadius.r30All,
        border: Border.all(color: BubdongColors.seatBroken, width: 2),
      ),
      child: CustomPaint(
        painter: const _StrikePainter(),
        child: Center(
          child: Text(
            label,
            style: BubdongTypography.buttonSemibold.copyWith(
              color: BubdongColors.seatBroken,
            ),
          ),
        ),
      ),
    );
  }
}

/// 왼쪽 아래에서 오른쪽 위로 긋는 빗금 (Figma Line 8: 좌우 14씩 안쪽, 위 6 · 아래 5, 2px)
class _StrikePainter extends CustomPainter {
  const _StrikePainter();

  static const _inset = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BubdongColors.seatBroken
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(_inset, size.height - 5),
      Offset(size.width - _inset, 6),
      paint,
    );
  }

  @override
  bool shouldRepaint(_StrikePainter oldDelegate) => false;
}
