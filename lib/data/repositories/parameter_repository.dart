import '../../core/params/app_params.dart';
import '../../domain/models/app_parameter.dart';

abstract interface class ParameterRepository {
  Future<AppParameter> get();

  Future<void> update(AppParameter parameter);
}

class InMemoryParameterRepository implements ParameterRepository {
  InMemoryParameterRepository({AppParameter? initial})
    : _value = initial ?? _defaults;

  AppParameter _value;

  static const _defaults = AppParameter(
    umkLabel: AppParams.umkLabel,
    umkAmount: AppParams.umkAmount,
    ojkPhoneDisplay: AppParams.ojkPhoneDisplay,
    ojkPhoneUrl: AppParams.ojkPhoneUrl,
    ojkWhatsappDisplay: AppParams.ojkWhatsappDisplay,
    ojkWhatsappUrl: AppParams.ojkWhatsappUrl,
    ojkWebsiteUrl: AppParams.ojkWebsiteUrl,
    updatedAt: AppParams.panduanDiperbarui,
  );

  @override
  Future<AppParameter> get() async => _value;

  @override
  Future<void> update(AppParameter parameter) async {
    _value = parameter;
  }
}
