import 'dart:io';

import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('资料访问写盘、重复去重且双方拉黑后不可见', () async {
    final directory = await Directory.systemTemp.createTemp(
      'youbanliao-visit-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/state.json');
    final seed = File('assets/community/seed.json').readAsString;
    final repo = DiskCommunityRepository(file, seed);
    final viewerId = (await repo.signIn('18800000000')).currentId!;
    final ownerId = (await repo.signIn('13900139000')).currentId!;
    await repo.signIn('18800000000');
    await repo.recordProfileVisit(ownerId);
    await repo.recordProfileVisit(ownerId);
    final reopened = DiskCommunityRepository(file, seed);
    final snapshot = await reopened.signIn('13900139000');
    expect(snapshot.visitorsFor(ownerId).single.author, viewerId);
    await reopened.setReaction(Reaction.block, viewerId, true);
    expect((await reopened.read()).visitorsFor(ownerId), isEmpty);
    await repo.signIn('18800000000');
    await expectLater(repo.recordProfileVisit(ownerId), throwsFormatException);
  });
}
