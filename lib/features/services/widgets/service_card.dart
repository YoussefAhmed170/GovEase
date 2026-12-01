import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/services/models/service_model.dart';

class ServiceCard extends StatelessWidget {
  final ServiceModel _service;
  const ServiceCard({super.key, required this._service});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        color: Colors.white,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            spacing: 8,
            textDirection: TextDirection.rtl,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.iconBackground,
                child: Image(image: AssetImage(_service.iconPath)),
              ),
              Expanded(
                child: Column(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _service.name,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      _service.description,
                      textDirection: TextDirection.rtl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.textHint, fontSize: 14),
                    ),

                    Wrap(
                      spacing: 8,
                      textDirection: TextDirection.rtl,
                      children: [
                        Text(
                          " ${_service.fee} جنيه",
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _service.bookingMethod,
                          style: TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _service.processingDuration,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios),
            ],
          ),
        ),
      ),
    );
  }
}
