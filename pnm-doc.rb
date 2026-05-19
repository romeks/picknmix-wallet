require 'rubygems'
require 'sqlite3'
require 'termios'
require 'date'

$db=""
$currency=0
$offline="Offline"
$threshold=25

class User
	def initialize()
		$ledgerid=1
		$dbid=1
		$vaultid=1

		$bankid=0
		$buyerid=123456
		$sellerid=234567
		$currency=200.00 		# initial currency
		$offline="Online"
		load_status()
		createdb()
	end

	def load_status
		puts "<< Load Status\n"

		infile=File.open("status.txt","rb")
		$currency=infile.readline.to_f
		$ledgerid=infile.readline.to_i
		$dbid=infile.readline.to_i
		$vaultid=infile.readline.to_i
		infile.close
		puts "<< Status: #{$currency} #{$ledgerid} #{$dbid} #{$vaultid}\n"
	end

	def createdb
		$db = SQLite3::Database.open( "user.db" )
		$db.execute("create TABLE IF NOT EXISTS Ledger ( LedgerNo INTEGER, BuyerID INTEGER, SellerID INTEGER, Amount REAL, Date TEXT , Purpose TEXT)")
		$db.execute("create TABLE IF NOT EXISTS Database ( DatabaseId INTEGER, Label TEXT, Key TEXT, Value INTEGER)")
		$db.execute("create TABLE IF NOT EXISTS Vault ( VaultId INTEGER, Label TEXT, Key TEXT, Value REAL)")

# Bidir Registration
		$db.execute("create TABLE IF NOT EXISTS Profiles ( ProfileId INTEGER PRIMARY KEY, ProfileName TEXT, ProfValue TEXT, CredentialId INTEGER, PublishedURL TEXT)")
		$db.execute("create TABLE IF NOT EXISTS Credentials ( CredentialId INTEGER PRIMARY KEY, Credential BIGINT)") 
		$db.execute("create TABLE IF NOT EXISTS Receipts ( ReceiptId INTEGER PRIMARY KEY, KeyT BLOB, URLPv STRING, URLPb STRING, NextCredential BIGINT )")
		$db.execute("create TABLE IF NOT EXISTS ServerReceipts ( ReceiptId INTEGER PRIMARY KEY, DigestB STRING, DigestV STRING, URLPb STRING, URLPv STRING, URIPb STRING, URIPv STRING )")
$db.execute("create TABLE IF NOT EXISTS TransactionTwin ( TransactionId INTEGER PRIMARY KEY, Credential INTEGER, KeyT1 BLOB, URLPv1 STRING, URLPb1 STRING, KeyT2 BLOB, URLPv2 STRING, URLPb2 STRING, NextCredential2 INTEGER )")
		print "<< Database created\n"
	end

# User Menu
#--------------------------
	def currency_exchange
		print "<< Add Currency\n"

		puts " Add/Remove Currency into required currency including bank payment, currency rounding and to current currency values."
		puts
		show_menu
	end

#--------------------------
	def buy_item
# Find Item Cost
# Currency -= Cost
# Add to Ledger

		print "<< Buy Item \n"
		show_menu
	end

#--------------------------
	def sell_item
# Find Item Cost
# Currency += Cost
# Add to Ledger

		print "<< Sell Item\n"
		show_menu
	end

#--------------------------
	def add_to_database
		puts "<< Add to Database\n"
		show_menu
	end

#--------------------------
	def search_database
		print "<< Search Database\n"
		show_menu
	end

#--------------------------
	def add_to_ledger
		print "<< Add to Ledger\n"
		show_menu
	end

#--------------------------
	def show_identity
		print "<< Show Identity\n"
		puts " Show your identity quickly to others. Used for identity checking and age verification. Also lets you Choose your default identity from a list of identities to be shown."
		puts
		show_menu
	end

#--------------------------
	def enrolment
		print "<< Service Enrolment\n"
		puts " Sign up / Login to Services when required. TBD."
		puts
		show_menu
	end

#--------------------------
	def go_onoffline
		print "<< Go On/Offline\n"
		puts " Toggle between Online and Offline mode. When Offline, transactions are queued and not performed."
		puts
		show_menu
	end

#--------------------------
	def wallettowallet
		print "<< Wallet to Wallet Comms\n"
		puts " Comms with Other Users directly with no Server input."
		puts
		show_menu
	end

#--------------------------
	def buysell_items
		print "<< Buy/Sell Items\n"
		puts " Buy/Sell Items from Other Users directly with no Server input."
		puts
		show_menu
	end

#--------------------------
	def show_transactions
# Display Ledger, Database, Vault
		print "<< Show Transactions\n"
		puts " Show the transactions performed in the wallet. This may include receipts if required."
		puts

		show_menu
	end

#--------------------------
	def save_status
		print "<< Save status\n"
		puts " Saves the current wallet status for wallet backup/recovery."
		puts

		#key="CurrencyVal"
		#puts"<< Vault: #{$vaultid} #{key} #{$currency}\n" 
		#$db.execute("INSERT INTO VAULT ( VaultID, Key, Value ) VALUES ( #{$vaultid}, #{key}, '#{pw}')")
		#$vaultid+=1

		outfile=File.open("status.txt","wb")
		outfile << $currency << "\n"
		outfile << $ledgerid << "\n"
		outfile << $dbid << "\n"
		outfile << $vaultid
		outfile.close
	end

#--------------------------
# Wallet Services
#--------------------------
   def show_wallet_menu
      print "<< Show menu\n"
      print "\nPNM Wallet Services\n\n"
		print "User: #{$user}\n"
		print "State: #{$offline}\n"
		print "Currency: #{$currency}\n\n"
      print "1. Consent Management\n"
      print "2. Connections Management\n"
      print "3. Notifications\n"
      print "4. Profile Management\n"
      print "5. Transfer and Recovery\n"
      print "6. Inventory Management\n"
      print "7. Transaction Processing\n"
      print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Main Menu\n\n"
   end

	def consent_management
		print "<< Consent Management\n"
		puts " Add/Delete/List Consents with Other Users."
		puts
		show_wallet_menu
	end

#--------------------------
	def connections_management
		print "<< Connections Management\n"
		puts " Add/Delete/List Connections with Other Users."
		puts
		show_wallet_menu
	end

#--------------------------
	def user_notifications
		print "<< User Notifications\n"
		puts "Add/Delete/List notifications from other Users."
		puts
		show_wallet_menu
	end

#--------------------------
	def profiles_management
		print "<< Profiles Management\n"
		puts " Add/Delete/List profiles for simple profile management."
		puts
		show_wallet_menu
	end

#--------------------------
	def transfer_recovery
		print "<< Wallet Transfer and Recovery\n"
		puts " Provide a simple system for wallet transfer and recovery. Currently, here there is Load/Save Status which performs this, but it is basic."
		puts
		show_wallet_menu
	end

#--------------------------
	def inventory_management
		print "<< Inventory Management\n"
		puts " Add/Remove/List contents of the wallet."
		puts
		show_wallet_menu
	end

#--------------------------
	def transaction_processing
		print "<< Transaction Processing\n"
		puts " Transaction processing and queue. Is this needed in Wallet Services?"
		puts
		show_wallet_menu
	end
	def wallet_services
		print "<< Wallet Services\n"
		show_wallet_menu

		show_wallet_menu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Consent Management
					puts "\nConsent Management\n"

					consent_management()
				when c == '2'	 #	Connections Management
					puts "\nConnections Management\n"

					connections_management()
				when c == '3'	 #	User Notifications
					puts "\nUser Notifications\n"

					user_notifications()
				when c == '4'	 #	Profiles Management
					puts "\nProfiles Management\n"

					profiles_management()
				when c == '5'	 #	Transfer and Recovery
					puts "\nTransfer and Recovery\n"

					transfer_recovery()
				when c == '6'	 #	Inventory Management
					puts "\nInventory Management\n"

					inventory_management()
				when c == '7'	 #	Transaction Processing
					puts "\nTransaction Processing\n"

					transaction_processing()
				when c == '8'	 #	Storage Services
					puts "\nStorage Services\n"

					storage_services()
				when c == '9'	 #	
					wallet_menu()
				when c == '0'	 #	
					puts "<< Quit Currency Menu\n"
			end
		end
		
		show_menu
	end

#--------------------------
# Storage Services
#--------------------------
	def show_storage_menu
      print "\nPNM Storage Menu\n\n"
      print "1. Add/Delete/Show Keys\n"
      print "2. Add/Delete/Show Credentials\n"
      print "3. Add/Delete/Show Data\n"
      print "4. Add/Delete/Show Custodial Keys\n\n"
      print "7. Cloud Storage Menu\n"
      print "8. Network Services Menu\n"
      print "9. Show Menu\n"
      print "0. Services Menu\n\n"
	end


	def key_storage
		print "<< Key Storage\n"
		puts " User key storage. Need storage for public/private/elliptic/other"
		puts
		show_storage_menu
	end
	def credential_storage
		print "<< Credential Storag\n"
		puts " Add/Delete/List User Credentials"
		puts
		show_storage_menu
	end

	def data_storage
		print "<< Data Storage\n"
		puts " Add/Delete/List Data - What is the Data here?"
		puts
		show_storage_menu
	end

	def custodial_key_storage
		print "<< Custodial Key Storage\n"
		puts " Custodial key storage. Need storage for public/private/elliptic/other"
		puts " Transaction processing and queue. Is this needed in Wallet Services?"
		puts
		show_storage_menu
	end

	def storage_services
		print "<< Storage Services\n"

		show_storage_menu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Add/Delete/Show Keys
					puts "\nAdd/Delete/Show Keys\n"

					key_storage()
				when c == '2'	 #	Add/Delete/Show Credentials
					puts "\nAdd/Delete/Show Credentials\n"

					credential_storage()
				when c == '3'	 #	Add/Delete/Show Data
					puts "\nAdd/Delete/Show Data\n"

					data_storage()
				when c == '4'	 #	Add/Delete/Show Custodial Keys
					puts "\nAdd/Delete/Show Custodial Keys\n"

					custodial_key_storage()
				when c == '7'	 #	
					cloud_storage_services()
				when c == '9'	 #	
					storage_menu()
				when c == '0'	 #	
					puts "<< Quit Currency Menu\n"
			end
		end
		
		wallet_services()
	end

#--------------------------
# Cloud Storage Services
#--------------------------
	def show_cloud_storage_menu
      print "\nPNM Storage Menu\n\n"
      print "1. Add/Delete/Show Keys\n"
      print "2. Add/Delete/Show Credentials\n"
      print "3. Add/Delete/Show Data\n"
      print "4. Add/Delete/Show Custodial Keys\n\n"
      print "5. Add/Delete/Show Delegated Access\n"
      print "6. Add/Delete/Show Wallet Contents Secure Storage\n"
      print "7. Add/Delete/Show User Records Secure Storage\n\n"
      print "8. Network Services Menu\n"
      print "9. Show Menu\n"
      print "0. Services Menu\n\n"
	end

	def cloud_key_storage
		print "<< Key Storage\n"
		puts " User key storage. Need storage for public/private/elliptic/other"
		puts
		show_cloud_storage_menu()
	end

	def cloud_credential_storage
		print "<< Credential Storage\n"
		puts " Add/Delete/List User Credentials"
		puts
		show_cloud_storage_menu()
	end

	def cloud_data_storage
		print "<< Data Storage\n"
		puts " Add/Delete/List Data - What is the Data here?"
		puts
		show_cloud_storage_menu()
	end

	def cloud_custodial_key_storage
		print "<< Custodial Key Storage\n"
		puts " Custodial key storage. Need storage for public/private/elliptic/other"
		puts " Transaction processing and queue. Is this needed in Wallet Services?"
		puts
		show_cloud_storage_menu()
	end

	def cloud_delegated_access_registry
		print "<< Delegated Access Registry\n"
		puts " Add/Delete/List Delegate Access."
		puts
		show_cloud_storage_menu()
	end

	def cloud_wallet_contents
		print "<< Wallet Contents Secure Storage\n"
		puts " Add/Delete/List Wallet Contents Secure Storage."
		puts
		show_cloud_storage_menu()
	end

	def cloud_user_records
		print "<< User Records Secure Storage\n"
		puts " Add/Delete/List User Records Secure Storage."
		puts
		show_cloud_storage_menu()
	end

	def cloud_storage_services
		print "<< CloudStorage Services\n"

		show_cloud_storage_menu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Add/Delete/Show Keys
					puts "\nAdd/Delete/Show Keys\n"

					cloud_key_storage()
				when c == '2'	 #	Add/Delete/Show Credentials
					puts "\nAdd/Delete/Show Credentials\n"

					cloud_credential_storage()
				when c == '3'	 #	Add/Delete/Show Data
					puts "\nAdd/Delete/Show Data\n"

					cloud_data_storage()
				when c == '4'	 #	Add/Delete/Show Custodial Keys
					puts "\nAdd/Delete/Show Custodial Keys\n"

					cloud_custodial_key_storage()
				when c == '5'	 #	Add/Delete/Show Delegated Access
					puts "\nAdd/Delete/Show Delegated Access Keys\n"

					cloud_delegated_access_registry()
				when c == '6'	 #	Add/Delete/Show Wallet Contents Secure Storage
					puts "\nAdd/Delete/Show Wallet Contents Secure Storage\n"

					cloud_wallet_contents()
				when c == '7'	 #	Add/Delete/Show User Records Secure Storage
					puts "\nAdd/Delete/Show User Records Secure Storage\n"

					cloud_user_records()
				when c == '8'	 #	Network Services
					puts "\nNetwork Services\n"

					network_services()
				when c == '9'	 #	
					cloud_storage_menu()
				when c == '0'	 #	
					puts "<< Quit Cloud Storage Menu\n"
			end
		end
		
		wallet_services()
	end
#--------------------------
# Network Services Menu
#--------------------------
	def show_network_services_menu
      print "\nPNM Network Services Menu\n\n"
      print "1. Add/Delete/Show Indexers\n"
      print "2. Add/Delete/Show Connectors\n"
      print "3. Add/Delete/Show Offline Synchronisers\n"
      print "4. Add/Delete/Show Trust Registry Items\n\n"
      print "9. Show Menu\n"
      print "0. Services Menu\n\n"
	end

	def indexers
		print "<< Indexers\n"
		puts " Add/Delete/Show Indexers."
		puts
		show_network_services_menu
	end

	def connectors
		print "<< Connectors\n"
		puts " Add/Delete/List Connectors"
		puts
		show_network_services_menu
	end

	def offline_synchronisers
		print "<< Offline Synchronisers\n"
		puts " Add/Delete/List Offline Synchronisers"
		puts
		show_network_services_menu
	end

	def trust_registry
		print "<< Trust Registry\n"
		puts " Add/Delete/List Trust Registry Items"
		puts
		show_network_services_menu
	end

	def network_services
		print "<< Network Services\n"

		show_network_services_menu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Indexers
					puts "\nAdd/Delete/Show Indexers\n"

					indexers()
				when c == '2'	 #	Add/Delete/Show Connectors
					puts "\nAdd/Delete/Show Connectors\n"

					connectors()
				when c == '3'	 #	Add/Delete/Show Offline Synchronisers
					puts "\nAdd/Delete/Show Offline Synchronisers\n"

					offline_synchronisers()
				when c == '4'	 #	Add/Delete/Show Trust Registry Items
					puts "\nAdd/Delete/Show Trust Registry Items\n"

					trust_registry()
				when c == '9'	 #	
					show_storage_menu()
				when c == '0'	 #	
					puts "<< Quit Currency Menu\n"
			end
		end
		
		wallet_services()
	end

#--------------------------
# Main Menu
#--------------------------

	def show_menu
		print "<< Show menu\n"

      print "\nPNM User Wallet\n\n"
		print "User: #{$user}\n"
		print "State: #{$offline}\n"
		print "Currency: #{$currency}\n\n"
      print "1. Show Identity\n"
      print "2. Service Enrolment\n"
      print "3. Currency Exchange\n"
      print "4. Go Offline/Online\n"
      print "5. Buy/Sell Items\n"
      print "6. Wallet to Wallet Comms\n"
      print "7. Show Transactions\n"
      print "8. Wallet Services Menu\n"
      print "9. Show Menu\n"
      print "0. Quit\n\n"
	end
end
#--------------------------

class Menu
	def initialize
		menu()
	end

   def show_menu
      print "\nPNM User Wallet\n\n"
		print "User: #{$user}\n"
		print "State: #{$offline}\n"
		print "Currency: #{$currency}\n\n"
      print "1. Show Identity\n"
      print "2. Service Enrolment\n"
      print "3. Currency Exchange\n"
      print "4. Go Offline/Online\n"
      print "5. Buy/Sell Items\n"
      print "6. Wallet to Wallet Comms\n"
      print "7. Show Transactions\n"
      print "8. Wallet Services Menu\n"
      print "9. Show Menu\n"
      print "0. Quit\n\n"
   end

	def menu()
		reg=User.new

		puts
      print "<< Login \n"
      print "<< Need to create login/password here \n\n"
                $user="Romek"
# Enter username/password

		puts "Display Current User, Online/Offline State and Current Currency in the Wallet. These values are loaded/saved from status.txt file."

		show_menu()
		t = Termios.tcgetattr(STDIN)
		t.lflag &= ~Termios::ICANON
#		t.lflag &= ~Termios::ECHO
		Termios.tcsetattr(STDIN,0,t)

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Show Identity
  					puts "\nShow Identity\n\n" 
					reg.show_identity()
				when c == '2'	 #	Service Enrolment
  					puts "\nService Enrolment\n\n"
					reg.enrolment()
				when c == '3'	 #	Currency Exchange
  					puts "\nExchange Currency\n\n"
					reg.currency_exchange()
				when c == '4'	 #	Go On/Offline
  					#puts "\nGo On/Offline\n\n"
					reg.go_onoffline()
				when c == '5'	 #	Buy/Sell Items
  					puts "\nBuy/Sell Items\n\n"
					reg.buysell_items()
				when c == '6'	 #	 Wallet to Wallet Comms
					puts "\nWallet to Wallet\n\n"
					reg.wallettowallet()
				when c == '7'	 #	Show Transactions
					puts "\nShow Transactions\n\n"
					reg.show_transactions()
				when c == '8'	 #	Wallet Services Menu
  					puts "\nWallet Services Menu\n\n"
					reg.wallet_services()
				when c == '9'	 #	Show Menu
  					puts "\nShow Menu\n\n"
					show_menu()
				when c == '0'	 #	Quit
					reg.save_status()
  					puts "\n\nQuit\n\n"
			end
		end
	end
end
Menu.new
