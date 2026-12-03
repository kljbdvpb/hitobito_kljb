# frozen_string_literal: true

#  Copyright (c) 2026, Katholische Landjugendbewegung Paderborn. This file is part of
#  hitobito_kljb and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_kljb.

# Das Postfach fuer den Verteiler-Retriever liegt auf einem Plesk-Dovecot mit Namespace
# "INBOX." und Trenner ".". Der Core (app/utils/imap/connector.rb) nutzt fest "Junk" und
# "Failed" und scheitert dort mit Net::IMAP::NoResponseError
# ("Client tried to access nonexistent namespace").
# Deshalb werden die Ordnernamen hier auf INBOX.Spam (\Junk) und INBOX.Failed gesetzt.
#
# Imap::Connector::MAILBOXES ist eine Konstante, die der Core lexikalisch referenziert;
# ein Prepend reicht daher nicht, die Konstante wird ersetzt. Idempotent (to_prepare).
module Kljb
  module Imap
    module Mailboxes
      MAILBOXES = { inbox: 'INBOX', spam: 'INBOX.Spam', failed: 'INBOX.Failed' }
                  .with_indifferent_access.freeze

      def self.apply!
        connector = ::Imap::Connector
        return if connector::MAILBOXES == MAILBOXES

        connector.send(:remove_const, :MAILBOXES)
        connector.const_set(:MAILBOXES, MAILBOXES)
      end
    end
  end
end
