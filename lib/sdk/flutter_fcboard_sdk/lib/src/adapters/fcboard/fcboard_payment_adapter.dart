import '../../api/interfaces/payment_api.dart';
import '../../api/models/payment_model.dart';
import '../../panels/fcboard/apis/fcboard_payment_api.dart';
import '../../panels/fcboard/models/fcboard_payment_models.dart';

class FCboardPaymentAdapter implements PaymentApi {
  final FCboardPaymentApi _api;

  FCboardPaymentAdapter(this._api);

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _api.getPaymentMethods();
    if (response.data == null) return [];
    return response.data!.map(_mapPaymentMethod).toList();
  }

  PaymentMethodModel _mapPaymentMethod(PaymentMethodInfo method) {
    return PaymentMethodModel(
      id: method.id.toString(),
      name: method.name,
      paymentMethod: method.name, // Fallback to name as identifier is not available
      handlingFeeFixed: 0, // Not available in PaymentMethodInfo
      handlingFeePercent: 0, // Not available in PaymentMethodInfo
      icon: method.icon,
      isAvailable: method.isAvailable,
      config: method.config,
      description: method.description,
      minAmount: method.minAmount,
      maxAmount: method.maxAmount,
    );
  }
}
