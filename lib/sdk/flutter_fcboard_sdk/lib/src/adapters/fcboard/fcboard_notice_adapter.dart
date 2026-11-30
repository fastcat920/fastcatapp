import '../../api/interfaces/notice_api.dart';
import '../../api/models/notice_model.dart';
import '../../panels/fcboard/apis/fcboard_notice_api.dart';
import '../../panels/fcboard/models/fcboard_notice_models.dart';

class FCboardNoticeAdapter implements NoticeApi {
  final FCboardNoticeApi _api;

  FCboardNoticeAdapter(this._api);

  @override
  Future<List<NoticeModel>> getNotices({int page = 1, int pageSize = 10}) async {
    final response = await _api.fetchNotices();
    if (response.data == null) return [];
    return response.data!.map(_mapNotice).toList();
  }

  NoticeModel _mapNotice(Notice notice) {
    return NoticeModel(
      id: notice.id,
      title: notice.title,
      content: notice.content,
      show: notice.show,
      imgUrl: notice.imgUrl,
      tags: notice.tags,
      createdAt: notice.createdAt,
      updatedAt: notice.updatedAt,
    );
  }
}
