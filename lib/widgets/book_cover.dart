import 'package:flutter/material.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';

/// Stylized book cover thumbnail/hero for a [Course].
class BookCover extends StatelessWidget {
  final Course course;
  final double size;

  const BookCover(this.course, {super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    final isBig = size >= 90;

    return Container(
      width: size,
      height: size * 1.3,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [course.color1, course.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(4),
          bottomLeft: Radius.circular(4),
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(55),
            blurRadius: size * 0.12,
            offset: Offset(size * 0.04, size * 0.06),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: size * 0.09,
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(60),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(4),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.all(size * 0.07),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.gold,
                  width: isBig ? 1.5 : 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(course.icon, color: AppColors.gold, size: size * 0.28),
                  if (isBig) ...[
                    SizedBox(height: size * 0.06),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: size * 0.05),
                      child: Text(
                        course.title,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size * 0.1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: size * 0.05),
                    Container(
                      width: size * 0.25,
                      height: 2,
                      color: AppColors.gold,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
