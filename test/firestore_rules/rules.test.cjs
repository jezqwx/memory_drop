const { before, beforeEach, after, test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  Timestamp,
  collection,
  deleteField,
  doc,
  getDoc,
  getDocs,
  limit,
  query,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} = require('firebase/firestore');

if (process.env.FIRESTORE_EMULATOR_HOST !== '127.0.0.1:8089') {
  throw new Error('These tests must run against the local demo Firestore emulator.');
}

const projectId = 'demo-memory-drop';
let env;
let owner;
let recipient;
let stranger;
let guest;

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    firestore: {
      host: '127.0.0.1',
      port: 8089,
      rules: fs.readFileSync(path.resolve(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
  owner = env.authenticatedContext('owner-test').firestore();
  recipient = env.authenticatedContext('recipient-test').firestore();
  stranger = env.authenticatedContext('stranger-test').firestore();
  guest = env.unauthenticatedContext().firestore();
});

beforeEach(async () => env.clearFirestore());
after(async () => env?.cleanup());

const capsule = (db, id = 'capsule-one') => doc(db, 'capsules', id);
const content = (db, id = 'capsule-one') =>
  doc(db, 'capsules', id, 'content', 'payload');
const invitation = (db, id = 'capsule-one', inviteId = 'invite-one') =>
  doc(db, 'capsules', id, 'invitations', inviteId);
const accountInviteId = (id = 'capsule-one') => `${id}_recipient-test`;
const accountInvitation = (db, id = 'capsule-one') =>
  invitation(db, id, accountInviteId(id));
const grant = (db, id = 'capsule-one', uid = 'recipient-test') =>
  doc(db, 'capsules', id, 'grants', uid);

async function createDraft(unlockAt, id = 'capsule-one') {
  await setDoc(capsule(owner, id), {
    ownerUid: 'owner-test',
    previewTitle: 'A small gift',
    lifecycle: 'draft',
    conditionType: 'date',
    unlockAt: Timestamp.fromDate(unlockAt),
    createdAt: serverTimestamp(),
    schemaVersion: 1,
  });
}

async function createSealed(unlockAt, id = 'capsule-one') {
  await createDraft(unlockAt, id);
  await setDoc(content(owner, id), {
    message: 'This text is private',
    createdAt: serverTimestamp(),
    schemaVersion: 1,
  });
  await updateDoc(capsule(owner, id), {
    lifecycle: 'sealed',
    sealedAt: serverTimestamp(),
  });
}

async function seedRecipientProfile() {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'publicProfiles', 'recipient-test'), {
      uid: 'recipient-test', handle: 'recipient_test',
      createdAt: Timestamp.now(), schemaVersion: 1,
    });
  });
}

async function createAccountInvitation(id = 'capsule-one') {
  await seedRecipientProfile();
  const batch = writeBatch(owner);
  batch.set(accountInvitation(owner, id), {
    capsuleId: id,
    ownerUid: 'owner-test',
    recipientUid: 'recipient-test',
    channel: 'account',
    status: 'pending',
    createdAt: serverTimestamp(),
    schemaVersion: 1,
  });
  batch.set(doc(owner, 'users', 'recipient-test', 'inbox', accountInviteId(id)), {
    capsuleId: id, ownerUid: 'owner-test', previewTitle: 'A small gift',
    channel: 'account', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await batch.commit();
}

async function acceptAccountInvitation(
  id = 'capsule-one', inviteId = accountInviteId(id), checkPending = true,
) {
  return runTransaction(recipient, async (transaction) => {
    const inviteRef = invitation(recipient, id, inviteId);
    const snapshot = await transaction.get(inviteRef);
    if (checkPending && snapshot.data().status !== 'pending') {
      throw new Error('Not pending');
    }
    transaction.update(inviteRef, {
      status: 'accepted',
      acceptedAt: serverTimestamp(),
    });
    transaction.set(grant(recipient, id), {
      ownerUid: 'owner-test',
      recipientUid: 'recipient-test',
      invitationId: inviteId,
      active: true,
      acceptedAt: serverTimestamp(),
      schemaVersion: 1,
    });
  });
}

const tokenId = 'AbCdEfGhIjKlMnOpQrStUvWxYz012345';

async function createLinkInvitation(
  expiresAt = new Date(Date.now() + 60_000),
  linkId = 'invite-one', linkToken = tokenId,
) {
  const batch = writeBatch(owner);
  batch.set(invitation(owner, 'capsule-one', linkId), {
    ownerUid: 'owner-test',
    channel: 'link',
    status: 'pending',
    tokenId: linkToken,
    createdAt: serverTimestamp(),
    schemaVersion: 1,
  });
  batch.set(doc(owner, 'inviteTokens', linkToken), {
    capsuleId: 'capsule-one',
    invitationId: linkId,
    ownerUid: 'owner-test',
    previewTitle: 'A small gift',
    state: 'unused',
    createdAt: serverTimestamp(),
    expiresAt: Timestamp.fromDate(expiresAt),
    schemaVersion: 1,
  });
  await batch.commit();
}

function claimLink(db, uid, linkId = 'invite-one', linkToken = tokenId) {
  return runTransaction(db, async (transaction) => {
    const tokenRef = doc(db, 'inviteTokens', linkToken);
    const snapshot = await transaction.get(tokenRef);
    if (snapshot.data().state !== 'unused') throw new Error('Already claimed');
    transaction.update(tokenRef, {
      state: 'claimed',
      claimedByUid: uid,
      claimedAt: serverTimestamp(),
    });
    transaction.update(invitation(db, 'capsule-one', linkId), { recipientUid: uid });
    transaction.set(doc(db, 'users', uid, 'inbox', linkId), {
      capsuleId: 'capsule-one', ownerUid: 'owner-test',
      previewTitle: snapshot.data().previewTitle, channel: 'link',
      createdAt: serverTimestamp(), schemaVersion: 1,
    });
  });
}

test('owner creates a draft and seals content; another UID cannot alter ownerUid', async () => {
  await assertSucceeds(createSealed(new Date(Date.now() + 60_000)));
  await assertFails(updateDoc(capsule(stranger), { ownerUid: 'stranger-test' }));
  await assertFails(updateDoc(capsule(owner), { ownerUid: 'stranger-test' }));
  await assertFails(updateDoc(content(owner), { message: 'Changed after sealing' }));
});

test('sender cannot impersonate another capsule owner', async () => {
  await assertFails(setDoc(capsule(stranger), {
    ownerUid: 'owner-test', previewTitle: 'Forged',
    lifecycle: 'draft', conditionType: 'date',
    unlockAt: Timestamp.fromDate(new Date(Date.now() + 60_000)),
    createdAt: serverTimestamp(), schemaVersion: 1,
  }));
  await createSealed(new Date(Date.now() + 60_000));
  await assertFails(setDoc(invitation(stranger), {
    ownerUid: 'owner-test', recipientUid: 'recipient-test',
    channel: 'account', status: 'pending',
    createdAt: serverTimestamp(), schemaVersion: 1,
  }));
});

test('content is denied to guests, strangers, and recipients before unlockAt', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createAccountInvitation();
  await assertSucceeds(acceptAccountInvitation());
  await assertFails(getDoc(content(guest)));
  await assertFails(getDoc(content(stranger)));
  await assertFails(getDoc(content(recipient)));
});

test('recipient with an accepted grant can read after unlockAt', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await assertSucceeds(acceptAccountInvitation());
  const snapshot = await assertSucceeds(getDoc(content(recipient)));
  assert.equal(snapshot.data().message, 'This text is private');
  await assertFails(getDoc(content(stranger)));
});

test('date gate opens after server time passes without changing system clock', async () => {
  await createSealed(new Date(Date.now() + 3000));
  await createAccountInvitation();
  await acceptAccountInvitation();
  await assertFails(getDoc(content(recipient)));
  await new Promise((resolve) => setTimeout(resolve, 4000));
  const freshRecipient = env.authenticatedContext('recipient-test').firestore();
  await assertSucceeds(getDoc(content(freshRecipient)));
});

test('recipient cannot mint a grant without an invitation', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await assertFails(setDoc(grant(recipient), {
    ownerUid: 'owner-test', recipientUid: 'recipient-test',
    invitationId: 'fake', active: true,
    acceptedAt: serverTimestamp(), schemaVersion: 1,
  }));
});

test('revoked invitation cannot be accepted', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await assertSucceeds(updateDoc(accountInvitation(owner), {
    status: 'revoked', revokedAt: serverTimestamp(),
  }));
  await assertFails(acceptAccountInvitation('capsule-one', accountInviteId(), false));
});

test('a link token is one-time, including concurrent claims', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await assertSucceeds(createLinkInvitation());
  const result = await Promise.allSettled([
    claimLink(recipient, 'recipient-test'),
    claimLink(stranger, 'stranger-test'),
  ]);
  assert.equal(result.filter((item) => item.status === 'fulfilled').length, 1);
  const token = await getDoc(doc(owner, 'inviteTokens', tokenId));
  const invite = await getDoc(invitation(owner));
  assert.equal(token.data().claimedByUid, invite.data().recipientUid);
  await assertFails(updateDoc(doc(stranger, 'inviteTokens', tokenId), {
    state: 'claimed', claimedByUid: 'stranger-test',
    claimedAt: serverTimestamp(),
  }));
});

test('link claim without inbox is rejected without consuming the token', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createLinkInvitation();
  const batch = writeBatch(recipient);
  batch.update(doc(recipient, 'inviteTokens', tokenId), {
    state: 'claimed', claimedByUid: 'recipient-test',
    claimedAt: serverTimestamp(),
  });
  batch.update(invitation(recipient), {recipientUid: 'recipient-test'});
  await assertFails(batch.commit());
  assert.equal((await getDoc(doc(owner, 'inviteTokens', tokenId))).data().state, 'unused');
  assert.equal((await getDoc(invitation(owner))).data().recipientUid, undefined);
});

test('expired link cannot be claimed and owner cannot claim their own link', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createLinkInvitation(new Date(Date.now() + 1_500));
  await assertFails(claimLink(owner, 'owner-test'));
  await new Promise((resolve) => setTimeout(resolve, 1_800));
  await assertFails(claimLink(recipient, 'recipient-test'));
  assert.equal((await getDoc(doc(owner, 'inviteTokens', tokenId))).data().state, 'unused');
});

test('link expiry cannot exceed thirty days', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await assertFails(createLinkInvitation(new Date(Date.now() + 31 * 86400_000)));
  assert.equal((await getDoc(invitation(owner))).exists(), false);
});

test('a cancelled capsule cannot be previewed or claimed by a link holder', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createLinkInvitation();
  await updateDoc(capsule(owner), {
    lifecycle: 'cancelled', cancelledAt: serverTimestamp(),
  });
  await assertFails(getDoc(doc(recipient, 'inviteTokens', tokenId)));
  await assertFails(claimLink(recipient, 'recipient-test'));
  assert.equal((await getDoc(doc(owner, 'inviteTokens', tokenId))).data().state, 'unused');
});

test('unknown token has no data and tokens cannot be listed', async () => {
  const missing = doc(recipient, 'inviteTokens', tokenId);
  const snapshot = await assertSucceeds(getDoc(missing));
  assert.equal(snapshot.exists(), false);
  await assertFails(getDocs(collection(recipient, 'inviteTokens')));
});

test('a claimed link grants no private access until acceptance and date', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createLinkInvitation();
  await claimLink(recipient, 'recipient-test');
  await assertFails(getDoc(content(recipient)));
  await assertFails(getDoc(content(stranger)));
  await assert.rejects(claimLink(stranger, 'stranger-test'));
  await acceptAccountInvitation('capsule-one', 'invite-one');
  await assertFails(getDoc(content(recipient)));
  await assertFails(getDoc(content(stranger)));
});

test('an accepted grant is revoked atomically and no longer reads content', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await acceptAccountInvitation();
  await assertSucceeds(getDoc(content(recipient)));
  const batch = writeBatch(owner);
  batch.update(accountInvitation(owner), {
    status: 'revoked', revokedAt: serverTimestamp(),
  });
  batch.update(grant(owner), {
    active: false, revokedAt: serverTimestamp(),
  });
  await assertSucceeds(batch.commit());
  await assertFails(getDoc(content(recipient)));
  await assertFails(getDoc(capsule(recipient)));
});

test('owner revokes an unused link token with its invitation', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createLinkInvitation();
  const batch = writeBatch(owner);
  batch.update(invitation(owner), {
    status: 'revoked', revokedAt: serverTimestamp(),
  });
  batch.update(doc(owner, 'inviteTokens', tokenId), { state: 'revoked' });
  await assertSucceeds(batch.commit());
  await assertFails(updateDoc(doc(recipient, 'inviteTokens', tokenId), {
    state: 'claimed', claimedByUid: 'recipient-test',
    claimedAt: serverTimestamp(),
  }));
});

test('link revocation cannot leave token and invitation out of sync', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createLinkInvitation();
  await assertFails(updateDoc(invitation(owner), {
    status: 'revoked', revokedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(doc(owner, 'inviteTokens', tokenId), {
    state: 'revoked',
  }));
  assert.equal((await getDoc(doc(owner, 'inviteTokens', tokenId))).data().state, 'unused');
});

test('recipient can accept a new link after old accepted link was revoked', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createLinkInvitation();
  await claimLink(recipient, 'recipient-test');
  await acceptAccountInvitation('capsule-one', 'invite-one');
  const revoke = writeBatch(owner);
  revoke.update(invitation(owner), {
    status: 'revoked', revokedAt: serverTimestamp(),
  });
  revoke.update(grant(owner), {
    active: false, revokedAt: serverTimestamp(),
  });
  await assertSucceeds(revoke.commit());

  const secondToken = 'ZbCdEfGhIjKlMnOpQrStUvWxYz012345';
  await createLinkInvitation(new Date(Date.now() + 60_000), 'invite-two', secondToken);
  await claimLink(recipient, 'recipient-test', 'invite-two', secondToken);
  await assertFails(updateDoc(grant(recipient), {
    active: true, invitationId: 'invite-two', acceptedAt: serverTimestamp(),
  }));
  await assertSucceeds(runTransaction(recipient, async (tx) => {
    const newInvite = invitation(recipient, 'capsule-one', 'invite-two');
    const grantRef = grant(recipient);
    await tx.get(newInvite);
    await tx.get(grantRef);
    tx.update(newInvite, {status: 'accepted', acceptedAt: serverTimestamp()});
    tx.update(grantRef, {
      active: true, invitationId: 'invite-two', acceptedAt: serverTimestamp(),
      revokedAt: deleteField(),
    });
  }));
  const freshRecipient = env.authenticatedContext('recipient-test').firestore();
  assert.equal((await getDoc(content(freshRecipient))).data().message, 'This text is private');
  assert.equal((await getDoc(invitation(owner))).data().status, 'revoked');
  assert.equal((await getDoc(invitation(owner, 'capsule-one', 'invite-two'))).data().status, 'accepted');
});

test('stranger cannot forge a link token for another owner', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  const forged = writeBatch(stranger);
  forged.set(invitation(stranger), {
    ownerUid: 'owner-test', channel: 'link', status: 'pending', tokenId,
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  forged.set(doc(stranger, 'inviteTokens', tokenId), {
    capsuleId: 'capsule-one', invitationId: 'invite-one',
    ownerUid: 'owner-test', previewTitle: 'A small gift', state: 'unused',
    createdAt: serverTimestamp(),
    expiresAt: Timestamp.fromDate(new Date(Date.now() + 60_000)),
    schemaVersion: 1,
  });
  await assertFails(forged.commit());
});

test('account inbox document is readable only by the recipient', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await createAccountInvitation();
  await assertSucceeds(getDoc(doc(recipient, 'users', 'recipient-test', 'inbox', accountInviteId())));
  await assertFails(getDoc(doc(stranger, 'users', 'recipient-test', 'inbox', accountInviteId())));
  await assertFails(getDocs(collection(stranger, 'users', 'recipient-test', 'inbox')));
});

test('link claim creates a private inbox entry and can be accepted', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createLinkInvitation();
  await assertSucceeds(claimLink(recipient, 'recipient-test'));
  await assertSucceeds(getDoc(doc(recipient, 'users', 'recipient-test', 'inbox', 'invite-one')));
  await assertSucceeds(acceptAccountInvitation('capsule-one', 'invite-one'));
  await assertSucceeds(getDoc(content(recipient)));
});

test('account send creates invitation and inbox in one batch', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await seedRecipientProfile();
  const batch = writeBatch(owner);
  batch.set(accountInvitation(owner), {
    capsuleId: 'capsule-one',
    ownerUid: 'owner-test', recipientUid: 'recipient-test',
    channel: 'account', status: 'pending',
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  batch.set(doc(owner, 'users', 'recipient-test', 'inbox', accountInviteId()), {
    capsuleId: 'capsule-one', ownerUid: 'owner-test',
    previewTitle: 'A small gift', channel: 'account',
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await assertSucceeds(batch.commit());
  await assertSucceeds(getDoc(accountInvitation(recipient)));
  await assertSucceeds(getDoc(doc(recipient, 'users', 'recipient-test', 'inbox', accountInviteId())));
  const ownCapsules = await assertSucceeds(getDocs(query(
    collection(owner, 'capsules'), where('ownerUid', '==', 'owner-test'), limit(50),
  )));
  assert.equal(ownCapsules.size, 1);
  const sent = await assertSucceeds(getDocs(query(
    collection(owner, 'capsules', 'capsule-one', 'invitations'), limit(50),
  )));
  assert.equal(sent.size, 1);
  const incoming = await assertSucceeds(getDocs(query(
    collection(recipient, 'users', 'recipient-test', 'inbox'), limit(50),
  )));
  assert.equal(incoming.size, 1);
});

test('account invitation requires a sealed capsule, real recipient and atomic inbox', async () => {
  await createDraft(new Date(Date.now() + 60_000));
  await seedRecipientProfile();
  const inviteData = {
    capsuleId: 'capsule-one', ownerUid: 'owner-test',
    recipientUid: 'recipient-test', channel: 'account', status: 'pending',
    createdAt: serverTimestamp(), schemaVersion: 1,
  };
  await assertFails(setDoc(accountInvitation(owner), inviteData));
  await createSealed(new Date(Date.now() + 60_000), 'another-capsule');
  await assertFails(setDoc(accountInvitation(owner), inviteData));
  await setDoc(content(owner), {
    message: 'Private', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await updateDoc(capsule(owner), {
    lifecycle: 'sealed', sealedAt: serverTimestamp(),
  });
  await assertFails(setDoc(accountInvitation(owner), inviteData));
  const forged = writeBatch(stranger);
  forged.set(accountInvitation(stranger), inviteData);
  forged.set(doc(stranger, 'users', 'recipient-test', 'inbox', accountInviteId()), {
    capsuleId: 'capsule-one', ownerUid: 'owner-test',
    previewTitle: 'A small gift', channel: 'account',
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await assertFails(forged.commit());
  await assertFails(setDoc(doc(stranger, 'users', 'recipient-test', 'inbox', 'stranger'), {
    capsuleId: 'capsule-one', ownerUid: 'owner-test',
    previewTitle: 'A small gift', channel: 'account',
    createdAt: serverTimestamp(), schemaVersion: 1,
  }));
});

test('concurrent account sends have one winner and cannot use alternate IDs', async () => {
  await createSealed(new Date(Date.now() + 60_000));
  await seedRecipientProfile();
  const send = () => {
    const batch = writeBatch(owner);
    batch.set(accountInvitation(owner), {
      capsuleId: 'capsule-one', ownerUid: 'owner-test',
      recipientUid: 'recipient-test', channel: 'account', status: 'pending',
      createdAt: serverTimestamp(), schemaVersion: 1,
    });
    batch.set(doc(owner, 'users', 'recipient-test', 'inbox', accountInviteId()), {
      capsuleId: 'capsule-one', ownerUid: 'owner-test',
      previewTitle: 'A small gift', channel: 'account',
      createdAt: serverTimestamp(), schemaVersion: 1,
    });
    return batch.commit();
  };
  const attempts = await Promise.allSettled([send(), send()]);
  assert.equal(attempts.filter((x) => x.status === 'fulfilled').length, 1);
  assert.equal(attempts.filter((x) => x.status === 'rejected').length, 1);
  await assertFails(setDoc(invitation(owner, 'capsule-one', 'alternate'), {
    capsuleId: 'capsule-one', ownerUid: 'owner-test',
    recipientUid: 'recipient-test', channel: 'account', status: 'pending',
    createdAt: serverTimestamp(), schemaVersion: 1,
  }));
});

test('unrelated UID cannot accept, revoke or read another account invitation', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await assertFails(updateDoc(accountInvitation(stranger), {
    status: 'accepted', acceptedAt: serverTimestamp(),
  }));
  await assertFails(setDoc(grant(stranger, 'capsule-one', 'stranger-test'), {
    ownerUid: 'owner-test', recipientUid: 'stranger-test',
    invitationId: accountInviteId(), active: true,
    acceptedAt: serverTimestamp(), schemaVersion: 1,
  }));
  await assertFails(updateDoc(accountInvitation(stranger), {
    status: 'revoked', revokedAt: serverTimestamp(),
  }));
  await assertFails(getDoc(accountInvitation(stranger)));
  await assertSucceeds(acceptAccountInvitation());
  await assertSucceeds(getDoc(content(recipient)));
  await assertFails(getDoc(content(stranger)));
});

test('accept and revoke race leaves no active grant after a completed revoke', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  const accept = acceptAccountInvitation();
  const revoke = runTransaction(owner, async (tx) => {
    const inviteRef = accountInvitation(owner);
    const grantRef = grant(owner);
    const invite = await tx.get(inviteRef);
    const existing = await tx.get(grantRef);
    if (invite.data().status !== 'pending' && invite.data().status !== 'accepted') {
      throw new Error('Final state');
    }
    tx.update(inviteRef, {status: 'revoked', revokedAt: serverTimestamp()});
    if (existing.exists()) {
      tx.update(grantRef, {active: false, revokedAt: serverTimestamp()});
    }
  });
  await Promise.allSettled([accept, revoke]);
  const current = await getDoc(accountInvitation(owner));
  if (current.data().status === 'accepted') {
    await assertSucceeds(runTransaction(owner, async (tx) => {
      const inviteRef = accountInvitation(owner);
      const grantRef = grant(owner);
      await tx.get(inviteRef);
      await tx.get(grantRef);
      tx.update(inviteRef, {status: 'revoked', revokedAt: serverTimestamp()});
      tx.update(grantRef, {active: false, revokedAt: serverTimestamp()});
    }));
  }
  assert.equal((await getDoc(accountInvitation(owner))).data().status, 'revoked');
  await assertFails(getDoc(content(recipient)));
});

test('recipient declines a pending invitation without gaining content access', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await assertSucceeds(runTransaction(recipient, async (tx) => {
    const ref = accountInvitation(recipient);
    const snap = await tx.get(ref);
    assert.equal(snap.data().status, 'pending');
    tx.update(ref, {status: 'declined', declinedAt: serverTimestamp()});
  }));
  await assertFails(acceptAccountInvitation('capsule-one', accountInviteId(), false));
  await assertFails(getDoc(content(recipient)));
});

test('draft message can be edited but sealed message cannot', async () => {
  await createDraft(new Date(Date.now() - 60_000));
  await assertSucceeds(setDoc(content(owner), {
    message: 'First text', createdAt: serverTimestamp(), schemaVersion: 1,
  }));
  await assertSucceeds(updateDoc(content(owner), {message: 'Second text'}));
  await assertSucceeds(updateDoc(capsule(owner), {
    lifecycle: 'sealed', sealedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(content(owner), {message: 'Third text'}));
});

test('draft and private content are created atomically', async () => {
  const batch = writeBatch(owner);
  batch.set(capsule(owner), {
    ownerUid: 'owner-test', previewTitle: 'A small gift',
    lifecycle: 'draft', conditionType: 'date',
    unlockAt: Timestamp.fromDate(new Date(Date.now() + 60_000)),
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  batch.set(content(owner), {
    message: 'Private', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await assertSucceeds(batch.commit());
  assert.equal((await getDoc(content(owner))).data().message, 'Private');
});

test('invalid private content rolls back the whole draft batch', async () => {
  const batch = writeBatch(owner);
  batch.set(capsule(owner), {
    ownerUid: 'owner-test', previewTitle: 'A small gift',
    lifecycle: 'draft', conditionType: 'date',
    unlockAt: Timestamp.fromDate(new Date(Date.now() + 60_000)),
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  batch.set(content(owner), {
    message: '', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  await assertFails(batch.commit());
  await env.withSecurityRulesDisabled(async (context) => {
    assert.equal((await getDoc(capsule(context.firestore()))).exists(), false);
  });
});

test('draft title and message update together; invalid message rolls back both', async () => {
  await createDraft(new Date(Date.now() + 60_000));
  await setDoc(content(owner), {
    message: 'First', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  const update = (title, message) => runTransaction(owner, async (tx) => {
    const capRef = capsule(owner);
    const contentRef = content(owner);
    await tx.get(capRef);
    await tx.get(contentRef);
    tx.update(capRef, {previewTitle: title});
    tx.update(contentRef, {message});
  });
  await assertSucceeds(update('Edited', 'Second'));
  await assertFails(update('Rolled back', ''));
  assert.equal((await getDoc(capsule(owner))).data().previewTitle, 'Edited');
  assert.equal((await getDoc(content(owner))).data().message, 'Second');
});

test('claimed link token cannot be claimed twice, even by first recipient', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createLinkInvitation();
  await assertSucceeds(claimLink(recipient, 'recipient-test'));
  await assert.rejects(claimLink(recipient, 'recipient-test'));
  await assertFails(getDoc(doc(stranger, 'users', 'recipient-test', 'inbox', 'invite-one')));
});

test('accepted invitation is revoked with its grant in a transaction', async () => {
  await createSealed(new Date(Date.now() - 60_000));
  await createAccountInvitation();
  await acceptAccountInvitation();
  await assertSucceeds(runTransaction(owner, async (tx) => {
    const inviteRef = accountInvitation(owner);
    const grantRef = grant(owner);
    const invite = await tx.get(inviteRef);
    await tx.get(grantRef);
    assert.equal(invite.data().status, 'accepted');
    tx.update(inviteRef, {status: 'revoked', revokedAt: serverTimestamp()});
    tx.update(grantRef, {active: false, revokedAt: serverTimestamp()});
  }));
  await assertFails(getDoc(content(recipient)));
});

test('public handle is reserved with its profile and cannot be taken twice', async () => {
  const batch = writeBatch(owner);
  batch.set(doc(owner, 'publicProfiles', 'owner-test'), {
    uid: 'owner-test', handle: 'owner_01', displayName: 'Owner',
    createdAt: serverTimestamp(), schemaVersion: 1,
  });
  batch.set(doc(owner, 'handles', 'owner_01'), {
    uid: 'owner-test', schemaVersion: 1,
  });
  await assertSucceeds(batch.commit());
  await assertSucceeds(getDoc(doc(recipient, 'handles', 'owner_01')));
  await assertSucceeds(getDoc(doc(recipient, 'publicProfiles', 'owner-test')));
  await assertFails(setDoc(doc(recipient, 'handles', 'owner_01'), {
    uid: 'recipient-test', schemaVersion: 1,
  }));
  await assertFails(getDocs(collection(recipient, 'handles')));
  await assertFails(getDocs(collection(recipient, 'publicProfiles')));
  await assertFails(updateDoc(doc(owner, 'handles', 'owner_01'), {uid: 'recipient-test'}));
  await assertFails(updateDoc(doc(owner, 'publicProfiles', 'owner-test'), {handle: 'new_name'}));
});

test('two accounts can register distinct IDs, with no private fields', async () => {
  const first = writeBatch(owner);
  first.set(doc(owner, 'publicProfiles', 'owner-test'), {
    uid: 'owner-test', handle: 'alpha_01', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  first.set(doc(owner, 'handles', 'alpha_01'), {uid: 'owner-test', schemaVersion: 1});
  await assertSucceeds(first.commit());
  const second = writeBatch(recipient);
  second.set(doc(recipient, 'publicProfiles', 'recipient-test'), {
    uid: 'recipient-test', handle: 'beta_01', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  second.set(doc(recipient, 'handles', 'beta_01'), {uid: 'recipient-test', schemaVersion: 1});
  await assertSucceeds(second.commit());
  assert.equal((await getDoc(doc(recipient, 'handles', 'alpha_01'))).data().uid, 'owner-test');
  const profile = (await getDoc(doc(recipient, 'publicProfiles', 'owner-test'))).data();
  assert.deepEqual(Object.keys(profile).sort(), ['createdAt', 'handle', 'schemaVersion', 'uid']);
  await assertFails(updateDoc(doc(recipient, 'publicProfiles', 'owner-test'), {displayName: 'Impostor'}));
  await assertFails(setDoc(doc(owner, 'handles', 'admin'), {uid: 'owner-test', schemaVersion: 1}));
});

test('concurrent claims for one ID have a single winner', async () => {
  async function claim(db, uid) {
    return runTransaction(db, async (tx) => {
      const profile = doc(db, 'publicProfiles', uid);
      const handle = doc(db, 'handles', 'shared_01');
      if ((await tx.get(profile)).exists() || (await tx.get(handle)).exists()) {
        throw new Error('taken');
      }
      tx.set(profile, {uid, handle: 'shared_01', createdAt: serverTimestamp(), schemaVersion: 1});
      tx.set(handle, {uid, schemaVersion: 1});
    });
  }
  const attempts = await Promise.allSettled([
    claim(owner, 'owner-test'), claim(recipient, 'recipient-test'),
  ]);
  assert.equal(attempts.filter((attempt) => attempt.status === 'fulfilled').length, 1);
  assert.equal(attempts.filter((attempt) => attempt.status === 'rejected').length, 1);
});

test('profile and handle must be created together without UID spoofing', async () => {
  await assertFails(setDoc(doc(owner, 'publicProfiles', 'owner-test'), {
    uid: 'owner-test', handle: 'solo_01', createdAt: serverTimestamp(), schemaVersion: 1,
  }));
  await assertFails(setDoc(doc(owner, 'handles', 'solo_01'), {
    uid: 'owner-test', schemaVersion: 1,
  }));
  const forged = writeBatch(owner);
  forged.set(doc(owner, 'publicProfiles', 'recipient-test'), {
    uid: 'recipient-test', handle: 'forged_01', createdAt: serverTimestamp(), schemaVersion: 1,
  });
  forged.set(doc(owner, 'handles', 'forged_01'), {
    uid: 'recipient-test', schemaVersion: 1,
  });
  await assertFails(forged.commit());
});

test('personal drops remain private and unrelated collections cannot be listed', async () => {
  await assertSucceeds(setDoc(doc(owner, 'users', 'owner-test', 'drops', 'old-drop'), {
    title: 'Private old drop',
  }));
  await assertSucceeds(getDoc(doc(owner, 'users', 'owner-test', 'drops', 'old-drop')));
  await assertFails(getDoc(doc(stranger, 'users', 'owner-test', 'drops', 'old-drop')));
  await assertFails(getDocs(collection(owner, 'inviteTokens')));
  await assertFails(getDocs(query(collection(owner, 'capsules'), limit(50))));
  await assertFails(getDoc(doc(owner, 'unknown', 'document')));
});

test('only the owner can change a personal drop lock', async () => {
  const path = ['users', 'owner-test', 'drops', 'lockable-drop'];
  await assertSucceeds(setDoc(doc(owner, ...path), {
    title: 'Private old drop', message: 'Still here', locked: false,
  }));
  await assertSucceeds(updateDoc(doc(owner, ...path), { locked: true }));
  await assertFails(updateDoc(doc(stranger, ...path), { locked: false }));
  const saved = await getDoc(doc(owner, ...path));
  assert.equal(saved.data().locked, true);
  assert.equal(saved.data().message, 'Still here');
});

test('owner list query must constrain ownerUid', async () => {
  await createDraft(new Date(Date.now() + 60_000));
  const own = query(
    collection(owner, 'capsules'),
    where('ownerUid', '==', 'owner-test'),
    limit(50),
  );
  const snapshot = await assertSucceeds(getDocs(own));
  assert.equal(snapshot.size, 1);
  await assertFails(getDocs(query(collection(stranger, 'capsules'), limit(50))));
});
