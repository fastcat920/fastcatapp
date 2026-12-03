import '../http/http_service.dart';
import '../../api/interfaces/user_api.dart';
import '../../api/interfaces/plan_api.dart';
import '../../api/interfaces/order_api.dart';
import '../../api/interfaces/subscription_api.dart';
import '../../api/interfaces/invite_api.dart';
import '../../api/interfaces/notice_api.dart';
import '../../api/interfaces/ticket_api.dart';
import '../../api/interfaces/config_api.dart';
import '../../api/interfaces/payment_api.dart';
import '../../api/interfaces/auth_api.dart';

import '../../panels/fcboard/apis/fcboard_login_api.dart';
import '../../panels/fcboard/apis/fcboard_register_api.dart';
import '../../panels/fcboard/apis/fcboard_user_info_api.dart';
import '../../panels/fcboard/apis/fcboard_send_email_code_api.dart';
import '../../panels/fcboard/apis/fcboard_reset_password_api.dart';
import '../../panels/fcboard/apis/fcboard_plan_api.dart';
import '../../panels/fcboard/apis/fcboard_order_api.dart';
import '../../panels/fcboard/apis/fcboard_payment_api.dart';
import '../../panels/fcboard/apis/fcboard_subscription_api.dart';
import '../../panels/fcboard/apis/fcboard_invite_api.dart';
import '../../panels/fcboard/apis/fcboard_ticket_api.dart';
import '../../panels/fcboard/apis/fcboard_notice_api.dart';
import '../../panels/fcboard/apis/fcboard_config_api.dart';
import '../../panels/fcboard/apis/fcboard_coupon_api.dart';

import '../../adapters/fcboard/fcboard_user_adapter.dart';
import '../../adapters/fcboard/fcboard_plan_adapter.dart';
import '../../adapters/fcboard/fcboard_order_adapter.dart';
import '../../adapters/fcboard/fcboard_subscription_adapter.dart';
import '../../adapters/fcboard/fcboard_invite_adapter.dart';
import '../../adapters/fcboard/fcboard_notice_adapter.dart';
import '../../adapters/fcboard/fcboard_ticket_adapter.dart';
import '../../adapters/fcboard/fcboard_config_adapter.dart';
import '../../adapters/fcboard/fcboard_payment_adapter.dart';
import '../../adapters/fcboard/fcboard_auth_adapter.dart';

class ApiFactory {
  final HttpService _httpService;
  final void Function(List<String>)? onGatewayUrls;

  ApiFactory(this._httpService, {this.onGatewayUrls});

  UserApi createUserApi() =>
      FCboardUserAdapter(FCboardUserInfoApi(_httpService));

  PlanApi createPlanApi() => FCboardPlanAdapter(FCboardPlanApi(_httpService));

  OrderApi createOrderApi() => FCboardOrderAdapter(
        FCboardOrderApi(_httpService),
        FCboardCouponApi(_httpService),
      );

  SubscriptionApi createSubscriptionApi() =>
      FCboardSubscriptionAdapter(FCboardSubscriptionApi(_httpService));

  InviteApi createInviteApi() =>
      FCboardInviteAdapter(FCboardInviteApi(_httpService));

  NoticeApi createNoticeApi() =>
      FCboardNoticeAdapter(FCboardNoticeApi(_httpService));

  TicketApi createTicketApi() =>
      FCboardTicketAdapter(FCboardTicketApi(_httpService));

  ConfigApi createConfigApi() =>
      FCboardConfigAdapter(FCboardConfigApi(_httpService));

  PaymentApi createPaymentApi() =>
      FCboardPaymentAdapter(FCboardPaymentApi(_httpService));

  AuthApi createAuthApi() => FCboardAuthAdapter(
        FCboardLoginApi(_httpService, onGatewayUrls: onGatewayUrls),
        FCboardRegisterApi(_httpService),
        FCboardSendEmailCodeApi(_httpService),
        FCboardResetPasswordApi(_httpService),
      );
}
