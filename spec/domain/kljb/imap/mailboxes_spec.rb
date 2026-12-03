# frozen_string_literal: true

#  Copyright (c) 2026, Katholische Landjugendbewegung Paderborn. This file is part of
#  hitobito_kljb and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_kljb.

require 'spec_helper'
require 'net/imap'

describe Kljb::Imap::Mailboxes do
  it 'setzt die Ordner auf den Dovecot-Namespace INBOX.' do
    expect(Imap::Connector::MAILBOXES).to eq(
      'inbox' => 'INBOX', 'spam' => 'INBOX.Spam', 'failed' => 'INBOX.Failed'
    )
    expect(Imap::Connector::MAILBOXES[:spam]).to eq('INBOX.Spam')
    expect(Imap::Connector::MAILBOXES).to be_frozen
  end

  it 'ist idempotent' do
    expect { described_class.apply! }.not_to change { Imap::Connector::MAILBOXES.object_id }
  end

  it 'verschiebt Mails in den Ordner mit Namespace' do
    allow(MailConfig).to receive(:legacy?).and_return(false)
    allow(MailConfig).to receive(:retriever_imap).and_return(address: 'imap.example.com')
    imap = double(:net_imap, uid_move: nil)
    connector = Imap::Connector.new
    connector.instance_variable_set(:@imap, imap)
    allow(connector).to receive(:perform).and_yield
    allow(connector).to receive(:select_mailbox)

    connector.move_by_uid(42, :inbox, :failed)

    expect(imap).to have_received(:uid_move).with(42, 'INBOX.Failed')
  end
end
