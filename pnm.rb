require 'rubygems'
require 'sqlite3'
require 'termios'
require 'date'

$db=""
$currency=0 
$offline="Offline"
$user="admin"
$userid=0
$index=0

class User
	def initialize()
		$ledgerid=1
		$dbid=1
		$vaultid=1
		$currency=200.00 		# initial currency
		$offline="Online"
		$buyerid=0
		$sellerid=0
		$bankid=100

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
		$db.execute("create TABLE IF NOT EXISTS Users ( UserId INTEGER, UserName TEXT, Password TEXT)")
		$db.execute("create TABLE IF NOT EXISTS Ledger ( LedgerNo INTEGER, UserName TEXT, BuyerID INTEGER, SellerID INTEGER, Amount REAL, Date TEXT , Purpose TEXT)")
		$db.execute("create TABLE IF NOT EXISTS Identity ( IdentityId INTEGER, UserName TEXT, IdentityType TEXT, DocumentName TEXT, DocumentNumber INTEGER, DocumentImageFile TEXT, UserNotes TEXT,IsDefault INTEGER)")
		$db.execute("create TABLE IF NOT EXISTS Vault ( VaultId INTEGER, UserName TEXT, Label TEXT, Key TEXT, Value REAL)")

		$db.execute("create TABLE IF NOT EXISTS Profiles ( ProfileId INTEGER PRIMARY KEY, UserName TEXT, ProfileName TEXT, ProfValue TEXT, CredentialId INTEGER, PublishedURL TEXT)")
		$db.execute("create TABLE IF NOT EXISTS Credentials ( CredentialId INTEGER PRIMARY KEY, UserName TEXT, Credential BIGINT)") 
		print "<< Database created\n"
	end
#--------------------------
	def currencymenu
		puts "Currency Value: #{$currency}\n"
		puts "\nChoose Currency to Add\n"
		puts "1. Pounds\n"
		puts "2. Dollars\n"
		puts "3. Euros\n"
		puts "4. Bitcoins\n"
		puts "5. BushPounds\n"
		puts "0. Quit\n"
	end

	def currency_exchange
		print "<< Add Currency\n"
# for now, I have a fixed exchange rate, based on the UKP
# bank takes 1% of currency exchange
# bush to UKP currently 1.12

		addcurrency=0.00
		bankcharge=0.01
		bushexchangerate=1.12

		ukpexchangerate=1*bushexchangerate
		dollarexchangerate=1.31*bushexchangerate
		euroexchangerate=1.14*bushexchangerate
		bitcoinexchangerate=4885.52*bushexchangerate
		
		currencymenu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Add Pounds
					puts "\nValue in UK Pounds to be added? (xx.yy)\n"
					addcurrency=/\n/.match(gets()).pre_match().to_f
					converted=(addcurrency*ukpexchangerate).round(2)
					charge=(converted*bankcharge).round(2)
					puts "<< UKP Exchange Rate: #{ukpexchangerate}\n"
					puts "<< UKP #{addcurrency} = BushPounds #{converted}"
					puts "<< Bank Charge: #{charge}\n"
					addcurrency=(converted-charge).round(2)

					puts "<< AddCurrency: #{addcurrency}\n\n"
					purpose='AddCurrencyPounds'
					$currency=($currency + addcurrency)

					#puts "Currency Value: #{$currency}\n"
					# Add action to Ledger
					current_time = DateTime.now
					date=current_time.strftime

					puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$bankid} #{addcurrency} #{date} #{purpose}\n"
					$db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$bankid}, #{addcurrency}, '#{date}', '#{purpose}')" )
					$ledgerid+=1

					currencymenu()
				when c == '2'	 #	Add Dollars
					puts "\nValue in Dollars to be added? (xx.yy)\n"
					addcurrency=/\n/.match(gets()).pre_match().to_f
					converted=(addcurrency*dollarexchangerate).round(2)
					charge=(converted*bankcharge).round(2)
					puts "<< US$ Exchange Rate: #{dollarexchangerate}\n"
					puts "<< US$ #{addcurrency} = BushPounds #{converted}"
					puts "<< Bank Charge: #{charge}\n"
					addcurrency=(converted-charge).round(2)
					
					puts "<< AddCurrency: #{addcurrency}\n\n"
					purpose='AddCurrencyDollars'
					$currency=($currency + addcurrency)
					#puts "Currency Value: #{$currency}\n"

					# Add action to Ledger
					current_time = DateTime.now
					date=current_time.strftime

					puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$bankid} #{addcurrency} #{date} #{purpose}\n"
					$db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$bankid}, #{addcurrency}, '#{date}', '#{purpose}')" )
					$ledgerid+=1

					currencymenu()
				when c == '3'	 #	Add Euros
					puts "\nValue in Euros to be added? (xx.yy)\n"
					addcurrency=/\n/.match(gets()).pre_match().to_f
					converted=(addcurrency*euroexchangerate).round(2)
					charge=(converted*bankcharge).round(2)
					puts "<< US$ Exchange Rate: #{euroexchangerate}\n"
					puts "<< US$ #{addcurrency} = BushPounds #{converted}"
					puts "<< Bank Charge: #{charge}\n"
					addcurrency=(converted-charge).round(2)
					
					puts "<< AddCurrency: #{addcurrency}\n\n"
					purpose='AddCurrencyEuros'
					$currency=($currency + addcurrency)
					#puts "Currency Value: #{$currency}\n"

					# Add action to Ledger
					current_time = DateTime.now
					date=current_time.strftime

					puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$bankid} #{addcurrency} #{date} #{purpose}\n"
					$db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$bankid}, #{addcurrency}, '#{date}', '#{purpose}')" )
					$ledgerid+=1

					currencymenu()
				when c == '4'	 #	Add Bitcoins
					puts "\nValue in Bitcoins to be added? (xx.yy)\n"
					addcurrency=/\n/.match(gets()).pre_match().to_f
					converted=(addcurrency*bitcoinexchangerate).round(2)
					charge=(converted*bankcharge).round(2)
					puts "<< B Exchange Rate: #{bitcoinexchangerate}\n"
					puts "<< B #{addcurrency} = BushPounds #{converted}"
					puts "<< Bank Charge: #{charge}\n"
					addcurrency=(converted-charge).round(2)

					puts "<< AddCurrency: #{addcurrency}\n\n"
					purpose='AddCurrencyBitcoins'
					$currency=($currency + addcurrency)
					#puts "Currency Value: #{$currency}\n"

					# Add action to Ledger
					current_time = DateTime.now
					date=current_time.strftime

					puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$bankid} #{addcurrency} #{date} #{purpose}\n"
					$db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$bankid}, #{addcurrency}, '#{date}', '#{purpose}')" )
					$ledgerid+=1

					currencymenu()
				when c == '5'	 #	Add BushPounds
					puts "\nValue in BushPounds to be added? (xx.yy)\n"
					addcurrency=/\n/.match(gets()).pre_match().to_f.round(2)

					puts "<< AddCurrency: #{addcurrency}\n\n"
					purpose='AddCurrencyBush'
					$currency=($currency + addcurrency)
					#puts "Currency Value: #{$currency}\n"

					# Add action to Ledger
					current_time = DateTime.now
					date=current_time.strftime

					puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$bankid} #{addcurrency} #{date} #{purpose}\n"
					$db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$bankid}, #{addcurrency}, '#{date}', '#{purpose}')" )
					$ledgerid+=1

					currencymenu()
				when c == '0'	 #	Add Pounds
					puts "<< Quit Currency Menu\n"
			end
		end
		print "<< Currency Added \n"
		show_menu
	end

#--------------------------
	def buysell_menu()
      print "\nBuy and Sell Menu\n\n"
      print "1. Buy Item\n"
      print "2. Sell Item\n"
      #print "3. \n"
      #print "4. \n"
      #print "5. \n\n"
      #print "6. \n"
      #print "7. \n"
      #print "8. \n"
      print "9. Show Menu\n"
      print "0. Main Menu\n\n"
   end
		
	def buysell_services()
      print "\nBuy and Sell Services\n\n"

		buysell_menu()
		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Show Current Identity
					buy_item()
						  when c == '2'	 #	Add New Identity
							  sell_item()
						  when c == '9'	 #	
							  buysell_menu()
						  when c == '0'	 #	
							  puts "<< Quit BuySell Menu\n"
					  end
				  end
				  
				  show_menu
			  end
			  
			  def buy_item
		  # Find Item Cost
		  # Currency -= Cost
		  # Add to Ledger

				  print "<< Buy Item \n"
				  puts "Enter Item Cost: \n"
				  cost=/\n/.match(gets()).pre_match().to_f
				  current_time = DateTime.now
				  date=current_time.strftime
				  purpose='BuyItem'

		  #temp fix for users - need proper user ids for here RS 10jan26
				  $buyerid=1
				  $sellerid=2
		  #end of temp fix for users - need proper user ids for here RS 10jan26

				  if ($currency-cost) < 0 then
					  puts "Not enough credits in account to proceed!\n";
				  else
					  $currency=($currency - cost).round(2)
					  puts "Currency Value: #{$currency}\n"

					  puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$sellerid} #{cost} #{date} #{purpose}\n"
					  $db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$sellerid}, #{cost}, '#{date}', '#{purpose}')" )
					  $ledgerid+=1
				  end

				  buysell_menu()
			  end

		  #--------------------------
			  def sell_item
		  # Find Item Cost
		  # Currency += Cost
		  # Add to Ledger

				  print "<< Sell Item\n"
				  puts "Enter Item Cost: \n"
				  cost=/\n/.match(gets()).pre_match().to_f

		  #temp fix for users - need proper user ids for here RS 10jan26
				  $buyerid=2
				  $sellerid=1
		  #end of temp fix for users - need proper user ids for here RS 10jan26

				  current_time = DateTime.now
				  date=current_time.strftime
				  purpose='SellItem'
				  $currency=($currency + cost).round(2)
				  puts "Currency Value: #{$currency}\n"

				  puts "<< Debug: #{$ledgerid} #{$user}, #{$buyerid} #{$sellerid} #{cost} #{date} #{purpose}\n"
				  $db.execute("INSERT INTO Ledger ( LedgerNo, UserName, BuyerID, SellerID, Amount, Date, Purpose ) VALUES ( #{$ledgerid}, '#{$user}', #{$buyerid}, #{$sellerid}, #{cost}, '#{date}', '#{purpose}')" )
				  $ledgerid+=1

				  buysell_menu()
			  end

		  #--------------------------
#Identity ( Index INTEGER, UserName TEXT, IdentityType TEXT, DocumentName TEXT, DocumentNumber INTEGER, DocumentImageFile TEXT, IsDefault INTEGER)")

   def identity_menu
      print "<< Show Identity Menu\n"

      print "\nIdentity Services\n\n"
      print "1. Show Current Identity\n"
      print "2. Add New Identity\n"
      print "3. List Identities\n"
      print "4. Change Default Identity\n"
      print "5. Delete Identity\n"
      print "6. Load Identities from File\n"
      print "7. Save Identities to File\n\n"
      print "8. DID Creation Menu\n"
      print "9. Show Menu\n"
      print "0. Main Menu\n\n"
   end

	def show_current_identity()
		print "<< Show Default Identity\n"

		#$db.execute("SELECT * FROM Identity )") do |row|
		$db.execute("SELECT * FROM Identity WHERE IsDefault=1") do |row|
                        p row
                end
		identity_menu()
	end
	
	def add_identity()
#Identity ( IdentityId INTEGER, UserName TEXT, IdentityType TEXT, DocumentName TEXT, DocumentNumber INTEGER, DocumentImageFile TEXT, UserNotes TEXT,IsDefault INTEGER)")
		doctype=docname=docfile=""
		docnumber=0

		print "<< Add Identity\n"

		puts "Enter Identity Document Type:" # Give choice of Identity types
		doctype=/\n/.match(gets()).pre_match()
		puts "Enter Document Name:" 
		docname=/\n/.match(gets()).pre_match()
		puts "Enter Document Number:" 
		docnumber=/\n/.match(gets()).pre_match()
		puts "Enter Document File:"
		docfile=/\n/.match(gets()).pre_match()

		puts "<< #{$index}, #{$user}, #{doctype}, #{docname}, #{docnumber}, #{docfile}"
		$db.execute("INSERT INTO Identity Values ( #{$index},'#{$user}','#{doctype}','#{docname}',#{docnumber},'#{docfile}','.',0 )")
		$index+=1
	end
	
	def list_identity()
		print "<< List Identities\n"
	
		$db.execute("SELECT * FROM Identity WHERE UserName='#{$user}'") do |row|
      	p row
      end

		identity_menu()
	end
	
	def change_identity()
		print "<< Change Default Identity\n"

		puts "Currently your Default Identity is:"
      $db.execute("SELECT * FROM Identity WHERE (UserName=#{$user} AND Default=1)") do |row|
			p row
		end

		identity_menu()
	end
	
	def delete_identity()
		print "<< Delete Identity\n"

		identity_menu()
	end
	
	def load_identity()
		print "<< Load Identities from File\n"


# eu wallet info
#Identity ( Index INTEGER, UserName TEXT, IdentityType TEXT, DocumentName TEXT, DocumentNumber INTEGER, DocumentImageFile TEXT, IsDefault INTEGER)")
#$user="Romek"

      infile=File.open("user_file","rb")
		begin
			loop do
				string=infile.readline.strip
				str=string.split(',')
				puts "<< #{str}"

				index=str[0]
				username=str[1]
				doctype=str[2]
				docname=str[3]
				docno=str[4]
				docfilename=str[5]
				usernotes=str[6]
				isdefault=str[7]

				$index+=1
				$db.execute("INSERT INTO Identity VALUES ( #{index},'#{username}','#{doctype}','#{docname}',#{docno},'#{docfilename}','#{usernotes}',#{isdefault} )")
			end
		rescue EOFError
		end
		infile.close

#File.open(path) do |f|
#  begin
#    loop do
#      line = f.readline
#      # parse
#    end
#  rescue EOFError
#  end
#----

		identity_menu()
	end
	
	def save_identity()
		print "<< Save Identities to File\n"

      outfile=File.open("out_file","wb")
		$db.execute("SELECT * FROM Identity WHERE UserName='#{$user}'") do |row|
      	p row
			outfile << row
			outfile << "\n"
      end
		outfile.close
		identity_menu()
	end

	def did_creation()
		print "<< DID Creation Menu\n"
	end
	
	def identity_services()
		print "<< Show Identity\n"

		identity_menu()
		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Show Current Identity
					show_current_identity()
				when c == '2'	 #	Add New Identity
					add_identity()
				when c == '3'	 #	List Identities
					list_identity()
				when c == '4'	 #	Change Default Identity
					change_identity()
				when c == '5'	 #	Delete Identity
					delete_identity()
				when c == '6'	 #	Load Identities from File
					load_identity()
				when c == '7'	 # Save Identities to File
					save_identity()
				when c == '8'	 #	DID Creation Menu
					did_creation()
				when c == '9'	 #	
					identity_menu()
				when c == '0'	 #	
					puts "<< Quit Identity Menu\n"
			end
		end
		
		show_menu
	end

#--------------------------
	def enrolment
		print "<< Service Enrolment\n"
		show_menu
	end

#--------------------------
	def go_onoffline
		print "<< Go On/Offline\n"
		if $offline=="offline" then $offline="online"
		else $offline="offline"
		end

		show_menu
	end

#--------------------------
   def wtow_menu()
      print "<< Show Wallet to Wallet Menu\n"
      
      print "\nWallet to Wallet Services\n\n"
      print "1. Send Message to User\n"
      print "2. Send Document to User\n"
      print "3. Show Business Card\n"
      print "4. Show Identity to User\n"
      #print "5. \n"
      #print "6. \n"
      #print "7. \n\n"
      #print "8. \n" 
      print "9. Show Menu\n"
      print "0. Main Menu\n\n"
   end
      
   def wtow_services() 
      print "<< Wallet to Wallet Comms\n"
      
      wtow_menu()
      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # 
               send_message()
            when c == '2'   # 
               send_document()
            when c == '3'   # 
               show_bizcard()
            when c == '4'   #
               show_identity()
            #when c == '5'  #
            #  delete_identity()
            #when c == '6'  #
            #  load_identity()
            #when c == '7'  #
            #  save_identity()
            #when c == '8'  #
            #  did_creation()
            when c == '9'   #
               wtow_menu()
            when c == '0'   #
               puts "<< Quit WtoW Menu\n"
         end
      show_menu
		end
	end

#--------------------------
	def buysell_items
		print "<< Buy/Sell Items\n"
		show_menu
	end

#--------------------------
	def show_transactions
# Display Ledger, Database, Vault

		print "<< Show Transactions\n"
		puts "Ledger:\n\n"
		$db.execute("SELECT * FROM Ledger") do |row|
			p row
		end
		puts
#		puts "Vault:\n\n"
#		$db.execute("SELECT * FROM Vault") do |row|
#			p row
#		end

		show_menu
	end

#--------------------------
	def save_status
		print "<< Save status\n"

		#key="CurrencyVal"
		#puts"<< Vault: #{$vaultid} #{key} #{$currency}\n" 
		#$db.execute("INSERT INTO VAULT ( VaultID, UserName, Key, Value ) VALUES ( #{$vaultid}, '#{$user}', #{key}, '#{pw}')")
		#$vaultid+=1

		outfile=File.open("status.txt","wb")
		outfile << $currency << "\n"
		outfile << $ledgerid << "\n"
		outfile << $dbid << "\n"
		outfile << $vaultid
		outfile.close
	end
#--------------------------
   def wallet_menu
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

   def consent_menu()
      print "\nConsent Services\n"
      print "1. Load Consent Request\n"
      print "2. Show Consent Request\n"
      print "3. Consent the Request\n"
      print "4. Selective Sharing\n"
      print "5. Save Consent Response\n"
      print "6. Show Transaction Log\n\n"
      #print "7. \n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
   def load_consent_request()
      puts "\n<< Load Consent Request\n"
   end      
               
   def show_consent_request()
      puts "\n<< Show Consent Request\n"
   end      
      
   def consent()
      puts "\n<< Consent\n"
   end 
      
   def selective_sharing()
      puts "\n<< Selective Sharing\n"
   end   
      
   def save_consent_response()
      puts "\n<< Save Consent Response\n"
   end
      
   def show_transaction_log()
      puts "\n<< Show Transaction Log\n"
   end

   def consent_services()
      puts "\nConsent Management\n"

      consent_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Load Consent Request
               load_consent_request()
            when c == '2'   # Show Consent Request
               show_consent_request()
            when c == '3'   # Consent
               consent()
            when c == '4'   # Selective Sharing
               selective_sharing()
            when c == '5'   # Save Consent Response
               save_consent_response()
            when c == '6'   # Show Transaction Log
               show_transaction_log()
            #when c == '7'  #
            #  puts "\nTransaction Processing\n"
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"

            #  storage_services()
            when c == '9'   #
               consent_menu()
            when c == '0'   #
               puts "<< Quit Consent Menu\n"
         end
      end

      wallet_menu()
   end

   def connections_menu()
      print "\nConnections Services\n"
      print "1. Onboarding\n"
      print "2. Data Issuance\n"
      print "3. Presentation/Verification\n"
      print "4. Signatures and Authentication\n\n"
      #print "5. \n"
      #print "6. \n\n"
      #print "7. \n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def onboarding()
		puts "\nOnboarding\n"

		connections_menu()
	end

	def data_issuance()
		puts "\nData Issuance\n"

		connections_menu()
	end

	def presentation_verification()
		puts "\nPresentation/Verification\n"

		connections_menu()
	end

	def signatures_authentication()
		puts "\nSignatures and Authentication\n"

		connections_menu()
	end

	def connections_management()
		puts "\nConnections Management\n"

      connections_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Onboarding
               onboarding()
            when c == '2'   # Data Issuance
               data_issuance()
            when c == '3'   # Presentation/Verification
               presentation_verification()
            when c == '4'   # Signatures and Authentication 
               signatures_authentication()
            #when c == '5'   #
            #   save_consent_response()
            #when c == '6'   #
            #   show_transaction_log()
            ##when c == '7'  #
            #  puts "\nTransaction Processing\n"
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"

            #  storage_services()
            when c == '9'   #
               connections_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def notifications_menu()
      print "\nNotification Services\n"
      print "1. Data Sharing Requests and Consent\n"
      print "2. Proactive Reminders and Document Expiry\n"
      print "3. Security and Fraud Alerts\n"
      print "4. Pre-Consent Notifications\n"
      print "5. Error Notifications\n"
      print "6. Authentication and Biometric Prompts\n"
      print "7. Usage Context\n\n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def data_sharing_requests_consent()
		puts "\nData Sharing Requests and Consent\n"

		notifications_menu()
	end

	def proactive_reminders_document_expiry()
		puts "\nProactive Reminders and Document Expiry\n"

		notifications_menu()
	end

	def security_fraud_alerts()
		puts "\nSecurity and Fraud Alerts\n"

		notifications_menu()
	end

	def preconsent_notifications()
		puts "\nPre-Consent Notifications\n"

		notifications_menu()
	end

	def error_notifications()
		puts "\nError Notifications\n"

		notifications_menu()
	end

	def authentication_biometric_prompts()
		puts "\nAuthentication and Biometric Prompts\n"

		notifications_menu()
	end

	def usage_context()
		puts "\nUsage Context\n"

		notifications_menu()
	end

	def notification_services()
		puts "\nNotification Services\n"

      notifications_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Data Sharing Requests and Consent
               data_sharing_requests_consent()
            when c == '2'   # Proactive Reminders and Document Expiry
               proactive_reminders_document_expiry()
            when c == '3'   # Security and Fraud Alerts
               security_fraud_alerts()
            when c == '4'   # Pre-Consent Notifications
               preconsent_notifications()
            when c == '5'   # Error Notifications
               error_notifications()
            when c == '6'   # Authentication and Biometric Prompts
               authentication_biometric_prompts()
            when c == '7'  # Usage Context
               usage_context()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
               notifications_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def profiles_menu()
      print "\nProfile Services\n"
      print "1. Data Sovereignty\n"
      print "2. Selective Disclosure\n"
      print "3. Credential Management\n"
      print "4. Privacy Tools\n\n"
      #print "5. Error Notifications\n"
      #print "6. Authentication and Biometric Prompts\n"
      #print "7. Usage Context\n\n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def data_sovereignty
		puts "\nData Sovereignty\n"

		profiles_menu()
	end

	def selective_disclosure()
		puts "\nSelective Disclosure\n"

		profiles_menu()
	end

	def credential_management()
		puts "\nCredential Management\n"

		profiles_menu()
	end

	def privacy_tools()
		puts "\nPrivacy Tools\n"

		profiles_menu()
	end

	def profile_services()
		puts "\nProfile Services\n"

      profiles_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Data Sovereignty
               data_sovereignty()
            when c == '2'   # Selective Disclosure
               selective_disclosure()
            when c == '3'   # Credential Management
               credential_management()
            when c == '4'   # Privacy Tools
               privacy_tools()
            #when c == '5'   # Error Notifications
            #   error_notifications()
            #when c == '6'   # Authentication and Biometric Prompts
            #   authentication_biometric_prompts()
            #when c == '7'  # Usage Context
            #   usage_context()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
               profiles_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def transfer_recovery_menu()
      print "\nProfile Services\n"
      print "1. Backup\n"
      print "2. Recovery\n"
      print "3. Migration\n\n"
      #print "4. Privacy Tools\n\n"
      #print "5. Error Notifications\n"
      #print "6. Authentication and Biometric Prompts\n"
      #print "7. Usage Context\n\n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def backup()
		puts "\nBackup\n"

		transfer_recovery_menu()
	end

	def recovery()
		puts "\nRecovery\n"

		transfer_recovery_menu()
	end

	def migration()
		puts "\nMigration\n"

		transfer_recovery_menu()
	end

	def transfer_recovery_management()
		puts "\nTransfer and Recovery Management\n"

      transfer_recovery_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Backup
               backup()
            when c == '2'   # Recovery
               recovery()
            when c == '3'   # Migration
               migration()
            #when c == '4'   # Privacy Tools
            #   privacy_tools()
            #when c == '5'   # Error Notifications
            #   error_notifications()
            #when c == '6'   # Authentication and Biometric Prompts
            #   authentication_biometric_prompts()
            #when c == '7'  # Usage Context
            #   usage_context()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
					transfer_recovery_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def inventory_menu()
      print "\nInventory Services\n"
      print "1. Saw-tooth Model\n"
      print "2. Offline Availability\n"
      print "3. Fallback Methods\n\n"
      #print "4. Privacy Tools\n\n"
      #print "5. Error Notifications\n"
      #print "6. Authentication and Biometric Prompts\n"
      #print "7. Usage Context\n\n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def sawtooth_model()
		puts "\nSaw-tooth Model\n"

		inventory_menu()
	end

	def offline_availability()
		puts "\nOffline Availability\n"

		inventory_menu()
	end

	def fallback_methods()
		puts "\nFallback Methods\n"

		inventory_menu()
	end

	def inventory_management()
		puts "\nInventory Management\n"

      inventory_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Saw-tooth Model
               sawtooth_model()
            when c == '2'   # Offline Availability
               offline_availability()
            when c == '3'   # Fallback Methods
               fallback_methods()
            #when c == '4'   # Privacy Tools
            #   privacy_tools()
            #when c == '5'   # Error Notifications
            #   error_notifications()
            #when c == '6'   # Authentication and Biometric Prompts
            #   authentication_biometric_prompts()
            #when c == '7'  # Usage Context
            #   usage_context()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
					inventory_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def key_management_menu()
      print "\nKey Management Services\n"
      print "1. Generate Keys\n"
      print "2. Load Keys\n"
      print "3. Save Keys\n\n"
      print "4. Show Keys in a Readable Way\n\n"
      #print "5. Error Notifications\n"
      #print "6. Authentication and Biometric Prompts\n"
      #print "7. Usage Context\n\n"
      #print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def generate_keys()
		puts "\nGneerate Keys\n"

		key_management_menu()
	end

	def load_keys()
		puts "\nLoad Keys\n"

		key_management_menu()
	end

	def save_keys()
		puts "\nSave Keys\n"

		key_management_menu()
	end

	def show_keys()
		puts "\nShow Keys\n"

		key_management_menu()
	end

	def key_managment_services()
		puts "\nKey Management Services\n"

      key_management_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Generate Keysl
               generate_keys()
            when c == '2'   # Load Keys
               load_keys()
            when c == '3'   # Save Keys
               save_keys()
            when c == '4'   # Show Keys in a Readable Way
               show_keys()
            #when c == '5'   # Error Notifications
            #   error_notifications()
            #when c == '6'   # Authentication and Biometric Prompts
            #   authentication_biometric_prompts()
            #when c == '7'  # Usage Context
            #   usage_context()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
					key_management_menu()
            when c == '0'   #
               puts "<< Quit Connections Menu\n"
         end
      end

		wallet_menu()
	end

   def storage_menu()
      print "\nStorage Services\n"
      print "1. Wallet Contents\n"
      print "2. User Records\n"
      print "3. Transaction Log\n"
      print "4. Delegated Access Registry\n"
      print "5. Credentials\n"
      print "6. Key Management\n"
      print "7. Other Data\n\n"
      ##print "8. Storage Services\n\n"
      print "9. Show Menu\n"
      print "0. Wallet Services Menu\n\n"
   end   
      
	def wallet_contents()
		puts "\nWallet Contents\n"

		storage_menu()
	end

	def user_records()
		puts "\nUser Records\n"

		storage_menu()
	end

	def transaction_log()
		puts "\nTransaction Log\n"

		storage_menu()
	end

	def delegated_access_registry()
		puts "\nDelegated Access Registry\n"

		storage_menu()
	end

	def credentials()
		puts "\nCredentials\n"

		storage_menu()
	end

	def cloud_key_management()
		puts "\nCloud Key Management\n"

		storage_menu()
	end

	def other_data()
		puts "\nOther Data\n"

		storage_menu()
	end

	def storage_services()
		puts "\nStorage Services\n"

      storage_menu()

      c = ''
      while c != '0' do  # Quit
         c = STDIN.getc.chr()
         case
            when c == '1'   # Wallet Contents
               wallet_contents()
            when c == '2'   # User Records
               user_records()
            when c == '3'   # Transaction Log
               transaction_log()
            when c == '4'   # Delegated Access Registry
               delegated_access_registry()
            when c == '5'   # Credentials
               credentials()
            when c == '6'   # Key Management
               cloud_key_management()
            when c == '7'  # Other Data
               other_data()
            #when c == '8'  # Storage Services
            #  puts "\nStorage Services\n"
            #  storage_services()
            when c == '9'   #
					storage_menu()
            when c == '0'   #
               puts "<< Quit Storage Menu\n"
         end
      end

		wallet_menu()
	end

	def wallet_services
		print "<< Wallet Services\n"

		wallet_menu()

		c = ''
		while c != '0' do	 #	Quit
  			c = STDIN.getc.chr()
			case
				when c == '1'	 #	Consent Management
					consent_services()
				when c == '2'	 #	Connections Management
					connections_management()
				when c == '3'	 #	Notifications
					notification_services()
				when c == '4'	 #	Profile Management
					profile_services()
				when c == '5'	 #	Transfer and Recovery
					transfer_recovery_management()
				when c == '6'	 #	Inventory Management
					inventory_management()
				when c == '7'	 #	Key Management
					key_managment_services()
				when c == '8'	 #	Storage Services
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

      print "<< Need to create login/password here \n\n"
                $user="Romek"
      print "<< Login \n"
# Enter username/password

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
					reg.identity_services()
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
					reg.buysell_services()
				when c == '6'	 #	 Wallet to Wallet Comms
					puts "\nWallet to Wallet\n\n"
					reg.wtow_services()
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
