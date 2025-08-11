# Define the service name
$serviceName = "YourServiceName" #Edit this with the name of your service
$serverHostname = $env:COMPUTERNAME

# Define the email settings
$smtpServer = "smtp-relay.gmail.com"
$smtpPort = 587
$smtpUsername = "username@company.com"
$smtpPassword = "your_password" #todo: retrieve using https call to the ccp (Invoke-WebRequest)
$emailFrom = "name@company.com" 
$emailTo = "recipient@company.com"
$emailSubject = "Service Alert: $serviceName is not running on the server $serverHostname"
$emailBody = "The $serviceName service is not running on the server $serverHostname."

# Define log file path
$logFilePath = "C:\Service_StatusChecker\Logs\ServiceMonitor.log" #todo: check if file path does exist, if not, require its creation (avoiding admin permission)

# Function to write logs
function Write-Log {
    param (
        [string]$Message
    )
    $timestamp = Get-Date -Format "dd-MM-yyyy HH:mm:ss"
    $logEntry = "$timestamp - $Message"
    Add-Content -Path $logFilePath -Value $logEntry
}

# Log script start
Write-Log "[INFO] Script started."

# Get the service object
$service = Get-Service -Name $serviceName

# Check if the service is not running
if ($service.Status -ne "Running") {

    Write-Log "[INFO] The service is not running. . .  Sending email"

    # Create a new email message
    $message = New-Object System.Net.Mail.MailMessage
    $message.From = $emailFrom
    $message.To.Add($emailTo)
    $message.Subject = $emailSubject
    $message.Body = $emailBody

    # Create a new SMTP client
    $client = New-Object System.Net.Mail.SmtpClient($smtpServer, $smtpPort)
    $client.EnableSsl = $true
    $client.Credentials = New-Object System.Net.NetworkCredential($smtpUsername, $smtpPassword)

    try {
        # Send the email
        $client.Send($message)
        Write-Log "[INFO] Email alert sent successfully."
    } catch {
        Write-Log "[ERROR] Failed to send email: $_"
    }


} else {
    Write-Log "[INFO] Service is running."

}
