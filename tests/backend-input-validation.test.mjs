import test from 'node:test';
import assert from 'node:assert/strict';
import {
  isOwnedMediaPath,
  isSupportedImagePayload,
  isWorkspaceData,
} from '../backend/input-validation.ts';

test('workspace payload accepts only non-null JSON objects, not arrays', () => {
  assert.equal(isWorkspaceData({ tasks: [] }), true);
  assert.equal(isWorkspaceData({}), true);
  assert.equal(isWorkspaceData(null), false);
  assert.equal(isWorkspaceData([]), false);
  assert.equal(isWorkspaceData('workspace'), false);
  assert.equal(isWorkspaceData(42), false);
});

test('image payload accepts supported MIME types and well-formed base64', () => {
  assert.equal(isSupportedImagePayload('AAAA', 'image/jpeg', 100), true);
  assert.equal(isSupportedImagePayload('AA==', 'image/png', 100), true);
  assert.equal(isSupportedImagePayload('AAAA', 'image/webp', 100), true);
  assert.equal(isSupportedImagePayload('', 'image/jpeg', 100), false);
  assert.equal(isSupportedImagePayload('not base64!', 'image/jpeg', 100), false);
  assert.equal(isSupportedImagePayload('AAAA', 'image/svg+xml', 100), false);
  assert.equal(isSupportedImagePayload('AAAA', 'image/jpeg', 3), false);
  assert.equal(isSupportedImagePayload(1234, 'image/jpeg', 100), false);
});

test('media paths are confined to the authenticated user scrapbook namespace', () => {
  assert.equal(isOwnedMediaPath('scrapbook/user-1/photo.jpg', 'user-1'), true);
  assert.equal(isOwnedMediaPath('scrapbook/user-2/photo.jpg', 'user-1'), false);
  assert.equal(isOwnedMediaPath('scrapbook/user-1/../private.jpg', 'user-1'), false);
  assert.equal(isOwnedMediaPath('scrapbook/user-1' + String.fromCharCode(92) + 'private.jpg', 'user-1'), false);
  assert.equal(isOwnedMediaPath('', 'user-1'), false);
  assert.equal(isOwnedMediaPath(null, 'user-1'), false);
});
